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
end
