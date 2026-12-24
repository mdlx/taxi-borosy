require "rails_helper"

RSpec.describe "Api::V1::Reservations", type: :request do
  def creer_compte(role, email)
    User.create!(first_name: "A", last_name: "B", email: email, phone_number: "0340000000", password: "password123", role: role)
  end

  def entetes(user)
    { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
  end

  let!(:manager) { creer_compte("manager", "gare_res@test.mg") }
  let!(:owner) { creer_compte("vehicle_owner", "own_res@test.mg") }
  let!(:voyageur) { creer_compte("passenger", "voyageur_res@test.mg") }
  let!(:tiers) { creer_compte("passenger", "tiers_res@test.mg") }
  let!(:vehicle) { Vehicle.create!(owner: owner, registration_number: "3131 TAB", brand: "Mercedes", model: "Sprinter", vehicle_type: "sprinter_19") }
  let!(:trip) { Trip.create!(vehicle: vehicle, created_by: manager, departure_city: "Antananarivo", arrival_city: "Toamasina", departure_time: 1.day.from_now, price_per_seat: 50000) }
  let!(:reservation) { trip.reservations.create!(user: voyageur, seat_number: "1", passenger_name: "Faly", passenger_phone: "0341234567") }

  def reserver(places, headers: {})
    post "/api/v1/trips/#{trip.id}/reservations",
         params: { seat_numbers: places, reservation: { passenger_name: "Zo", passenger_phone: "0330000000" } },
         headers: headers
  end

  def erreur
    JSON.parse(response.body)["error"]
  end

  describe "GET /api/v1/reservations/:id" do
    it "hides a reservation from strangers looking it up by id" do
      get "/api/v1/reservations/#{reservation.id}"
      expect(response).to have_http_status(:not_found)

      get "/api/v1/reservations/#{reservation.id}", headers: entetes(tiers)
      expect(response).to have_http_status(:not_found)
    end

    it "shows it to its passenger, to the manager and to whoever holds the booking code" do
      get "/api/v1/reservations/#{reservation.id}", headers: entetes(voyageur)
      expect(response).to have_http_status(:ok)

      get "/api/v1/reservations/#{reservation.id}", headers: entetes(manager)
      expect(response).to have_http_status(:ok)

      get "/api/v1/reservations/#{reservation.booking_code}"
      expect(response).to have_http_status(:ok)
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

    it "lets the passenger cancel, and the seat can be sold again" do
      post "/api/v1/reservations/#{reservation.id}/cancel", headers: entetes(voyageur)
      expect(response).to have_http_status(:ok)

      reserver(%w[1])
      expect(response).to have_http_status(:created)
    end
  end

  describe "POST /api/v1/reservations/:id/pay_deposit" do
    it "is reserved to the passenger and the manager" do
      post "/api/v1/reservations/#{reservation.id}/pay_deposit"
      expect(response).to have_http_status(:unauthorized)

      post "/api/v1/reservations/#{reservation.id}/pay_deposit", headers: entetes(tiers)
      expect(response).to have_http_status(:not_found)

      post "/api/v1/reservations/#{reservation.id}/pay_deposit", headers: entetes(voyageur)
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["message"]).to include("30 % payé")
    end

    it "does not bring a cancelled ticket back to life" do
      reservation.cancel!

      post "/api/v1/reservations/#{reservation.id}/pay_deposit", headers: entetes(voyageur)
      expect(response).to have_http_status(:unprocessable_entity)
      expect(reservation.reload.status).to eq("cancelled")
      expect(reservation.payments).to be_empty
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
             params: { seat_numbers: %w[2], payment_method: "troc", reservation: { passenger_name: "Zo", passenger_phone: "0330000000" } }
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
        trip.update!(status: statut)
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
      expect(response.body).not_to include("0341234567")
    end
  end
end
