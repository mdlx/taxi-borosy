require "rails_helper"

RSpec.describe "Api::V1::Vehicles", type: :request do
  let!(:owner) { User.create!(first_name: "Owner", last_name: "Fleet", email: "fleet@taxi.mg", phone_number: "0320000000", password: "password", role: "vehicle_owner") }
  let(:owner_token) { JsonWebToken.encode(user_id: owner.id) }

  describe "POST /api/v1/vehicles" do
    it "allows vehicle owner to create a vehicle with layout" do
      post "/api/v1/vehicles",
           params: {
             vehicle: {
               brand: "Mercedes",
               model: "Sprinter 313",
               registration_number: "7788 TAF",
               vehicle_type: "sprinter_19"
             }
           },
           headers: { "Authorization" => "Bearer #{owner_token}" }

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["registration_number"]).to eq("7788 TAF")
      expect(json["total_seats"]).to eq(19)
      expect(json["seat_layout"]).to be_present
    end
  end

  describe "GET /api/v1/vehicles" do
    it "keeps the owner's phone number from the public" do
      Vehicle.create!(owner: owner, registration_number: "5151 TAG", brand: "VW", model: "Crafter", vehicle_type: "sprinter_19")

      get "/api/v1/vehicles"
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include(owner.phone_number)
    end
  end

  describe "editing a vehicle that already carries tickets" do
    let!(:manager) { User.create!(first_name: "Mgr", last_name: "Gare", email: "gare@taxi.mg", phone_number: "0340000009", password: "password", role: "manager") }
    let!(:vehicle) { Vehicle.create!(owner: owner, registration_number: "4242 TAG", brand: "VW", model: "Crafter", vehicle_type: "sprinter_19") }
    let!(:trip) { Trip.create!(vehicle: vehicle, created_by: manager, departure_city: "Antananarivo", arrival_city: "Toliara", departure_time: 2.days.from_now, price_per_seat: 60000) }
    let(:entetes) { { "Authorization" => "Bearer #{owner_token}" } }

    it "accepts the change while no seat has been sold" do
      patch "/api/v1/vehicles/#{vehicle.id}", params: { vehicle: { notes: "Galerie renforcée" } }, headers: entetes

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["editable"]).to be(true)
    end

    it "refuses the change once a seat is booked" do
      trip.reservations.create!(seat_number: "7", passenger_name: "Faly", passenger_phone: "+261 34 00 000 00")

      patch "/api/v1/vehicles/#{vehicle.id}", params: { vehicle: { total_seats: 12 } }, headers: entetes

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["error"]).to include("ne peut pas être modifié")
      expect(vehicle.reload.total_seats).to eq(19)
    end

    it "refuses the removal too, tickets and departures being destroyed with it" do
      trip.reservations.create!(seat_number: "7", passenger_name: "Faly", passenger_phone: "+261 34 00 000 00")

      delete "/api/v1/vehicles/#{vehicle.id}", headers: entetes

      expect(response).to have_http_status(:unprocessable_entity)
      expect(Vehicle.exists?(vehicle.id)).to be(true)
    end
  end
end
