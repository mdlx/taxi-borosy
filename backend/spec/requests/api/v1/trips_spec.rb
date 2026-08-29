require "rails_helper"

RSpec.describe "Api::V1::Trips", type: :request do
  let!(:manager) { User.create!(first_name: "Mgr", last_name: "Gare", email: "mgr_req@test.mg", phone_number: "0340000000", password: "password", role: "manager") }
  let!(:owner) { User.create!(first_name: "Own", last_name: "Flotte", email: "own_req@test.mg", phone_number: "0320000000", password: "password", role: "vehicle_owner") }
  let!(:vehicle) { Vehicle.create!(owner: owner, registration_number: "9999 TAB", brand: "Mercedes", model: "Sprinter", vehicle_type: "sprinter_19") }
  let!(:trip) { Trip.create!(vehicle: vehicle, created_by: manager, departure_city: "Antananarivo", arrival_city: "Toamasina", departure_time: 1.day.from_now, price_per_seat: 45000) }
  let(:manager_token) { JsonWebToken.encode(user_id: manager.id) }

  describe "GET /api/v1/trips" do
    it "lists trips with availability and 30% advance deposit price" do
      get "/api/v1/trips"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to be >= 1
      first_trip = json.first
      expect(first_trip["price_per_seat"]).to eq(45000.0)
      expect(first_trip["deposit_price"]).to eq(13500.0)
      expect(first_trip["remaining_price"]).to eq(31500.0)
    end
  end

  describe "POST /api/v1/trips/:trip_id/reservations" do
    it "reserves seat and validates 30% deposit" do
      post "/api/v1/trips/#{trip.id}/reservations", params: {
        reservation: {
          seat_number: "1",
          passenger_name: "Voahirana",
          passenger_phone: "+261 34 55 666 77"
        },
        pay_now: true,
        payment_method: "mvola"
      }

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      res = json["reservation"]
      expect(res["seat_number"]).to eq("1")
      expect(res["deposit_amount"]).to eq(13500.0)
      expect(res["remaining_amount"]).to eq(31500.0)
      expect(res["status"]).to eq("confirmed")
      expect(res["payment_status"]).to eq("deposit_paid")
    end
  end

  describe "GET /api/v1/trips/:id/manifest" do
    it "returns manifest for manager with financial summary" do
      res = trip.reservations.create!(seat_number: "2", passenger_name: "Test Pass", passenger_phone: "034")
      res.confirm_deposit!(payment_method: "mvola")

      get "/api/v1/trips/#{trip.id}/manifest", headers: { "Authorization" => "Bearer #{manager_token}" }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["summary"]["reserved_seats"]).to eq(1)
      expect(json["summary"]["total_collected"]).to eq(13500.0)
      expect(json["summary"]["total_remaining_to_collect"]).to eq(31500.0)
      expect(json["passengers"].size).to eq(1)
    end
  end
end
