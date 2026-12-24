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
      expect(track_json["parcel"].keys).not_to include("sender_phone", "receiver_phone", "receiver_cin")
    end
  end

  describe "GET /api/v1/parcels/:id" do
    let!(:parcel) do
      Parcel.create!(registered_by: manager, sender_name: "Bao", sender_phone: "0341111111", receiver_name: "Koto",
                     receiver_phone: "0322222222", receiver_cin: "501", origin_city: "A", destination_city: "B", price: 25000)
    end

    def lire(role, telephone)
      user = User.create!(first_name: "T", last_name: "T", email: "#{role}_colis@test.mg", phone_number: telephone, password: "password123", role: role)
      get "/api/v1/parcels/#{parcel.id}", headers: { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
    end

    it "hides other people's parcels" do
      lire("passenger", "0399999999")
      expect(response).to have_http_status(:not_found)

      lire("vehicle_owner", "0399999998")
      expect(response).to have_http_status(:not_found)
    end

    it "shows the sender their parcel, without phone numbers nor identity card" do
      lire("passenger", "0341111111")
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("0322222222")
      expect(JSON.parse(response.body)).not_to have_key("receiver_cin")
    end

    it "gives the manager the full record" do
      get "/api/v1/parcels/#{parcel.id}", headers: { "Authorization" => "Bearer #{manager_token}" }
      expect(JSON.parse(response.body)["receiver_cin"]).to eq("501")
    end
  end
end
