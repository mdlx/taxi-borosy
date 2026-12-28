require "rails_helper"

RSpec.describe "Api::V1::Reservations", type: :request do
  def creer_compte(role, numero)
    User.create!(first_name: "A", last_name: "B", phone_number: numero, password: "password123", role: role)
  end

  def entetes(user)
    { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
  end

  before { allow(Rails.configuration.x).to receive(:ouvert_au_public).and_return(true) }

  let!(:manager) { creer_compte("manager", "034 60 000 01") }
  let!(:owner) { creer_compte("vehicle_owner", "034 60 000 02") }
  let!(:voyageur) { creer_compte("passenger", "034 60 000 03") }
  let!(:tiers) { creer_compte("passenger", "034 60 000 04") }
  let!(:vehicle) { Vehicle.create!(owner: owner, registration_number: "3131 TAB", brand: "Mercedes", model: "Sprinter", vehicle_type: "sprinter_19") }
  let!(:trip) { Trip.create!(vehicle: vehicle, created_by: manager, departure_city: "Antananarivo", arrival_city: "Toamasina", departure_time: 1.day.from_now, price_per_seat: 50000) }
  let!(:reservation) { trip.reservations.create!(user: voyageur, seat_number: "1", passenger_name: "Faly", passenger_phone: "+261341234567") }

  def reserver(places, headers: {})
    post "/api/v1/trips/#{trip.id}/reservations",
         params: { seat_numbers: places, reservation: { passenger_name: "Zo", passenger_phone: "0330000000" } },
         headers: headers
  end

  def erreur
    JSON.parse(response.body)["error"]
  end

  describe "GET /api/v1/reservations/:id" do
    it "hides a reservation from anonymous callers and from strangers" do
      get "/api/v1/reservations/#{reservation.id}"
      expect(response).to have_http_status(:unauthorized)

      get "/api/v1/reservations/#{reservation.id}", headers: entetes(tiers)
      expect(response).to have_http_status(:not_found)
    end

    it "shows it to its passenger and to the manager, booking code included" do
      get "/api/v1/reservations/#{reservation.id}", headers: entetes(voyageur)
      expect(response).to have_http_status(:ok)

      get "/api/v1/reservations/#{reservation.id}", headers: entetes(manager)
      expect(response).to have_http_status(:ok)

      # Le code seul n'ouvre plus rien : il faut être connecté et en être le
      # propriétaire (ou le guichet).
      get "/api/v1/reservations/#{reservation.booking_code}", headers: entetes(voyageur)
      expect(response).to have_http_status(:ok)

      get "/api/v1/reservations/#{reservation.booking_code}"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /api/v1/reservations/my_bookings" do
    it "no longer lists the tickets of a phone number to anonymous callers" do
      get "/api/v1/reservations/my_bookings", params: { phone: "0341234567" }
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/reservations/:id/cancel" do
    it "refuses anonymous callers and other passengers" do
      post "/api/v1/reservations/#{reservation.id}/cancel"
      expect(response).to have_http_status(:unauthorized)

      post "/api/v1/reservations/#{reservation.id}/cancel", headers: entetes(tiers)
      expect(response).to have_http_status(:not_found)
      expect(reservation.reload.status).to eq("pending")
    end

    it "tells the counter how much to give back on a paid ticket" do
      reservation.encaisser!
      post "/api/v1/reservations/#{reservation.id}/cancel", headers: entetes(manager)

      expect(JSON.parse(response.body)["refund_amount"]).to eq(50000.0)
      expect(reservation.reload.payment_status).to eq("refunded")
      expect(trip.reservations.total_encaisse).to eq(0)
    end

    it "lets the passenger cancel, and the seat can be sold again" do
      post "/api/v1/reservations/#{reservation.id}/cancel", headers: entetes(voyageur)
      expect(response).to have_http_status(:ok)

      reserver(%w[1])
      expect(response).to have_http_status(:created)
    end
  end

  describe "POST /api/v1/trips/:trip_id/reservations" do
    it "refuses a seat the vehicle does not have, for the whole group" do
      expect { reserver(%w[2 999]) }.not_to change(Reservation, :count)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(erreur).to include("999")
    end

    it "refuses a seat marked out of service on the plan" do
      plan = vehicle.seat_layout
      plan["seats"].find { |place| place["number"] == "5" }["state"] = "disabled"
      vehicle.update!(seat_layout: plan)

      reserver(%w[5])
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "still names the seats already taken" do
      reserver(%w[1 2])
      expect(response).to have_http_status(:unprocessable_entity)
      expect(erreur).to include("Place(s) 1 déjà réservée(s)")
    end

    it "reports an unknown payment method in plain words and books nothing" do
      expect {
        post "/api/v1/trips/#{trip.id}/reservations",
             params: { seat_numbers: %w[2], pay_now: true, payment_method: "troc", reservation: { passenger_name: "Zo", passenger_phone: "0330000000" } },
             headers: entetes(manager)
      }.not_to change(Reservation, :count)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(erreur).to include("Saisie refusée")
      expect(erreur).not_to match(/translation missing/i)
    end

    it "closes a departure whose time has passed, unless it is still boarding" do
      trip.update_columns(departure_time: 10.minutes.ago)
      reserver(%w[2])
      expect(response).to have_http_status(:unprocessable_entity)

      trip.update_columns(status: "boarding")
      reserver(%w[2])
      expect(response).to have_http_status(:created)
    end

    it "sells only until boarding" do
      trip.update!(status: "boarding")
      reserver(%w[2])
      expect(response).to have_http_status(:created)

      %w[in_transit completed cancelled].each do |statut|
        # Fixture : on force l'état, la machine à états interdit justement
        # de repasser un départ terminé à l'état suivant.
        trip.update_columns(status: statut)
        reserver(%w[3])
        expect(response).to have_http_status(:unprocessable_entity)
        expect(erreur).to include("n'accepte plus")
      end
    end
  end

  describe "GET /api/v1/trips/:id" do
    it "tells which seats are taken without saying by whom" do
      get "/api/v1/trips/#{trip.id}"

      expect(JSON.parse(response.body)["seat_status_map"]["1"]).to eq("seat_number" => "1", "status" => "pending")
      expect(response.body).not_to include("Faly")
      expect(response.body).not_to include("+261341234567")
    end
  end
end
