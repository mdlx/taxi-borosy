require "rails_helper"

RSpec.describe "Api::V1::Trips", type: :request do
  let!(:manager) { User.create!(first_name: "Mgr", last_name: "Gare", phone_number: "+261347000001", password: "password", role: "manager") }
  let!(:owner) { User.create!(first_name: "Own", last_name: "Flotte", phone_number: "+261347000002", password: "password", role: "vehicle_owner") }
  let!(:vehicle) { Vehicle.create!(owner: owner, registration_number: "9999 TAB", brand: "Mercedes", model: "Sprinter", vehicle_type: "sprinter_19") }
  let!(:trip) { Trip.create!(vehicle: vehicle, created_by: manager, departure_city: "Antananarivo", arrival_city: "Toamasina", departure_time: 1.day.from_now, price_per_seat: 45000) }
  let(:manager_token) { JsonWebToken.encode(user_id: manager.id) }

  describe "GET /api/v1/trips" do
    it "lists trips with availability to a signed-in user" do
      get "/api/v1/trips", headers: { "Authorization" => "Bearer #{manager_token}" }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to be >= 1
      first_trip = json.first
      expect(first_trip["price_per_seat"]).to eq(45000.0)
    end

    it "keeps its departures private while the app only serves the counters" do
      get "/api/v1/trips"
      expect(response).to have_http_status(:unauthorized)

      allow(Rails.configuration.x).to receive(:ouvert_au_public).and_return(true)
      get "/api/v1/trips"
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /api/v1/trips/:trip_id/reservations" do
    def vendre(headers: { "Authorization" => "Bearer #{manager_token}" }, **options)
      post "/api/v1/trips/#{trip.id}/reservations",
           params: { reservation: { seat_number: "1", passenger_name: "Voahirana", passenger_phone: "034 55 666 77" }, **options },
           headers: headers
    end

    it "sells a seat at the counter for the full fare" do
      vendre(pay_now: true, payment_method: "cash")

      expect(response).to have_http_status(:created)
      res = JSON.parse(response.body)["reservation"]
      expect(res).to include("status" => "confirmed", "payment_status" => "fully_paid", "amount_paid" => 45000.0, "amount_due" => 0.0)

      billet = Reservation.find(res["id"])
      expect(billet.user).to be_nil
      expect(billet.payments.sole).to have_attributes(payment_type: "full", collected_by: manager)
    end

    it "holds a seat without payment when asked to" do
      vendre(pay_now: false)

      res = JSON.parse(response.body)["reservation"]
      expect(res).to include("status" => "pending", "payment_status" => "unpaid", "amount_due" => 45000.0)
    end

    it "is closed to the public for now" do
      vendre(headers: {})
      expect(response).to have_http_status(:forbidden)
      expect(trip.reservations).to be_empty
    end

    it "never lets the public declare a ticket paid, once open" do
      allow(Rails.configuration.x).to receive(:ouvert_au_public).and_return(true)
      vendre(headers: {}, pay_now: true)

      expect(response).to have_http_status(:created)
      expect(JSON.parse(response.body)["reservation"]["payment_status"]).to eq("unpaid")
    end
  end

  describe "GET /api/v1/trips/:id/manifest" do
    it "returns manifest for manager with financial summary" do
      res = trip.reservations.create!(seat_number: "2", passenger_name: "Test Pass", passenger_phone: "034")
      res.encaisser!(payment_method: "mvola")
      trip.reservations.create!(seat_number: "3", passenger_name: "Impayé", passenger_phone: "034")
      trip.reservations.create!(seat_number: "4", passenger_name: "Annulé", passenger_phone: "034").cancel!

      get "/api/v1/trips/#{trip.id}/manifest", headers: { "Authorization" => "Bearer #{manager_token}" }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["summary"]["reserved_seats"]).to eq(2)
      expect(json["summary"]["total_collected"]).to eq(45000.0)
      expect(json["summary"]["total_remaining_to_collect"]).to eq(45000.0)
      expect(json["passengers"].size).to eq(2)
    end
  end
end
