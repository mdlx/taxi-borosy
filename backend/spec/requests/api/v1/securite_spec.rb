require "rails_helper"

# Ce qui protège l'application au-delà des écrans : le serveur ne fait pas
# confiance au client. Chaque cas vient de l'audit de sécurité — un écran
# masqué ne vaut rien si l'API répond.
RSpec.describe "Api::V1 · Securite", type: :request do
  def creer_compte(role, numero)
    User.create!(first_name: "A", last_name: "B", phone_number: numero, password: "password123", role: role)
  end

  def entetes(user)
    { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: user.id, v: user.token_version)}" }
  end

  let!(:manager) { creer_compte("manager", "034 60 100 01") }
  let!(:proprietaire) { creer_compte("vehicle_owner", "034 60 100 02") }
  let!(:autre_proprietaire) { creer_compte("vehicle_owner", "034 60 100 03") }
  let!(:passager) { creer_compte("passenger", "034 60 100 04") }

  let!(:vehicule) do
    Vehicle.create!(owner: proprietaire, registration_number: "1111 TAB", brand: "Mercedes",
                    model: "Sprinter", vehicle_type: "sprinter_19")
  end
  let!(:autre_vehicule) do
    Vehicle.create!(owner: autre_proprietaire, registration_number: "2222 TAB", brand: "Mercedes",
                    model: "Sprinter", vehicle_type: "sprinter_19")
  end
  let!(:depart) do
    Trip.create!(vehicle: vehicule, created_by: manager, departure_city: "Antananarivo",
                 arrival_city: "Toamasina", departure_time: 1.day.from_now, price_per_seat: 50000)
  end

  def vendre(place: "1", paye: false)
    reservation = depart.reservations.create!(user: passager, seat_number: place, passenger_name: "Faly",
                                              passenger_phone: "+261341234567")
    reservation.encaisser! if paye
    reservation
  end

  describe "la deconnexion revoque le jeton" do
    it "refuse le jeton emis avant" do
      jeton = JsonWebToken.encode(user_id: passager.id, v: passager.token_version)
      get "/api/v1/auth/me", headers: { "Authorization" => "Bearer #{jeton}" }
      expect(response).to have_http_status(:ok)

      post "/api/v1/auth/logout", headers: { "Authorization" => "Bearer #{jeton}" }
      expect(response).to have_http_status(:no_content)

      get "/api/v1/auth/me", headers: { "Authorization" => "Bearer #{jeton}" }
      expect(response).to have_http_status(:unauthorized)
    end

    it "laisse les autres jetons du compte pour compte" do
      # Une deconnexion ne touche que les jetons antérieurs : les suivants,
      # émis après, restent valables.
      post "/api/v1/auth/logout", headers: entetes(passager)
      expect(response).to have_http_status(:no_content)

      get "/api/v1/auth/me", headers: entetes(passager.reload)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "la connexion de demonstration" do
    it "n'ouvre rien pour un role inconnu au lieu de tomber sur le premier compte" do
      post "/api/v1/auth/quick_demo_login", params: { role: "directeur_general" }

      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)).not_to have_key("token")
    end
  end

  describe "un depart qui porte des billets" do
    it "ne change plus d'heure ni de destination" do
      vendre

      patch "/api/v1/trips/#{depart.id}",
            params: { trip: { departure_time: 2.days.from_now } },
            headers: entetes(manager)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["error"]).to include("billets vendus")
      expect(depart.reload.departure_time).to be_within(1.minute).of(1.day.from_now)
    end

    it "change encore de statut et de notes, pour le guichet" do
      vendre

      patch "/api/v1/trips/#{depart.id}", params: { trip: { status: "boarding" } }, headers: entetes(manager)
      expect(response).to have_http_status(:ok)
      expect(depart.reload.status).to eq("boarding")

      patch "/api/v1/trips/#{depart.id}", params: { trip: { notes: "Quai B" } }, headers: entetes(manager)
      expect(response).to have_http_status(:ok)
      expect(depart.reload.notes).to eq("Quai B")
    end
  end

  describe "le vehicule d'un depart" do
    it "ne se reaffecte pas sur la flotte d'un autre proprietaire" do
      patch "/api/v1/trips/#{depart.id}",
            params: { trip: { vehicle_id: autre_vehicule.id } },
            headers: entetes(proprietaire)

      expect(response).to have_http_status(:forbidden)
      expect(depart.reload.vehicle_id).to eq(vehicule.id)
    end

    it "ne se reaffecte pas sous billets vendus, meme pour le chef de gare" do
      vendre

      patch "/api/v1/trips/#{depart.id}",
            params: { trip: { vehicle_id: autre_vehicule.id } },
            headers: entetes(manager)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(depart.reload.vehicle_id).to eq(vehicule.id)
    end
  end

  describe "annuler un depart" do
    it "rembourse chaque billet vendu et journalise la sortie de caisse" do
      vendre(place: "1", paye: true)
      vendre(place: "2")

      expect {
        delete "/api/v1/trips/#{depart.id}", headers: entetes(manager)
      }.to change(Payment, :count).by(1)

      expect(response).to have_http_status(:ok)
      expect(depart.reload.status).to eq("cancelled")

      remboursement = Payment.last
      expect(remboursement.payment_type).to eq("refund")
      expect(remboursement.amount).to eq(50000)
      expect(remboursement.collected_by).to eq(manager)

      annulee = depart.reservations.find_by(seat_number: "1")
      expect(annulee.status).to eq("cancelled")
      expect(annulee.payment_status).to eq("refunded")
      expect(Reservation.total_rembourse).to eq(50000)
    end

    it "rembourse aussi quand l'annulation passe par un changement de statut" do
      vendre(place: "1", paye: true)

      patch "/api/v1/trips/#{depart.id}", params: { trip: { status: "cancelled" } }, headers: entetes(manager)

      expect(response).to have_http_status(:ok)
      expect(depart.reload.status).to eq("cancelled")
      expect(depart.reservations.sole).to have_attributes(status: "cancelled", payment_status: "refunded")
    end

    it "refuse un depart deja termine" do
      depart.update_columns(status: "completed")

      delete "/api/v1/trips/#{depart.id}", headers: entetes(manager)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(depart.reload.status).to eq("completed")
    end
  end

  describe "l'etat d'un depart" do
    it "ne repasse pas un depart termine en vente" do
      depart.update_columns(status: "completed")

      patch "/api/v1/trips/#{depart.id}", params: { trip: { status: "scheduled" } }, headers: entetes(manager)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(depart.reload.status).to eq("completed")
    end

    it "suit le chemin embarquement, parti, termine" do
      patch "/api/v1/trips/#{depart.id}", params: { trip: { status: "boarding" } }, headers: entetes(manager)
      patch "/api/v1/trips/#{depart.id}", params: { trip: { status: "in_transit" } }, headers: entetes(manager)
      patch "/api/v1/trips/#{depart.id}", params: { trip: { status: "completed" } }, headers: entetes(manager)

      expect(depart.reload.status).to eq("completed")
    end
  end

  describe "supprimer un vehicule" do
    it "garde l'historique de ses depart et de ses encaissements" do
      expect {
        delete "/api/v1/vehicles/#{vehicule.id}", headers: entetes(proprietaire)
      }.not_to change(Vehicle, :count)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["error"]).to include("historique")
      expect(Trip.where(vehicle_id: vehicule.id).count).to eq(1)
    end
  end

  describe "annuler un billet apres le depart" do
    it "est refuse au voyageur" do
      reservation = vendre(paye: true)
      depart.update_columns(departure_time: 10.minutes.ago)

      post "/api/v1/reservations/#{reservation.id}/cancel", headers: entetes(passager)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(reservation.reload.status).to eq("confirmed")
    end

    it "reste ouvert au guichet, qui journalise le remboursement" do
      reservation = vendre(paye: true)
      depart.update_columns(departure_time: 10.minutes.ago)

      post "/api/v1/reservations/#{reservation.id}/cancel", headers: entetes(manager)

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["refund_amount"]).to eq(50000.0)
      expect(reservation.reload.payment_status).to eq("refunded")
      expect(Payment.where(payment_type: "refund").count).to eq(1)
    end
  end
end
