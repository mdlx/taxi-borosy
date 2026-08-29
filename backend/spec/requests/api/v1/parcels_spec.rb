require "rails_helper"

RSpec.describe "Api::V1::Parcels", type: :request do
  let!(:manager) { User.create!(first_name: "Manager", last_name: "Desk", email: "parcel_mgr@taxi.mg", phone_number: "0340000000", password: "password", role: "manager") }
  let(:manager_token) { JsonWebToken.encode(user_id: manager.id) }

  describe "POST /api/v1/parcels and GET /api/v1/parcels/track/:code" do
    it "creates parcel at counter and allows public tracking" do
      post "/api/v1/parcels",
           params: {
             parcel: {
               sender_name: "Bao",
               sender_phone: "0341111111",
               receiver_name: "Koto",
               receiver_phone: "0322222222",
               origin_city: "Antananarivo",
               destination_city: "Toamasina",
               weight_kg: 5.0,
               price: 25000
             }
           },
           headers: { "Authorization" => "Bearer #{manager_token}" }

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      tracking = json["parcel"]["tracking_number"]
      expect(tracking).to start_with("COLIS-")

      # Public tracking without token
      get "/api/v1/parcels/track/#{tracking}"
      expect(response).to have_http_status(:ok)
      track_json = JSON.parse(response.body)
      expect(track_json["found"]).to eq(true)
      expect(track_json["parcel"]["sender_name"]).to eq("Bao")
    end
  end
end
