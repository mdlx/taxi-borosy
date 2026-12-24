require "rails_helper"

RSpec.describe "Api::V1::Auth", type: :request do
  describe "POST /api/v1/auth/register" do
    it "creates a new user and returns JWT token" do
      post "/api/v1/auth/register", params: {
        user: {
          first_name: "Jean",
          last_name: "Marc",
          email: "jean.marc@example.com",
          phone_number: "+261 34 12 345 67",
          password: "password123",
          role: "passenger"
        }
      }

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["token"]).to be_present
      expect(json["user"]["email"]).to eq("jean.marc@example.com")
      expect(json["user"]["role"]).to eq("passenger")
    end

    it "refuses to create a manager account" do
      expect {
        post "/api/v1/auth/register", params: {
          user: { first_name: "X", last_name: "Y", email: "intrus@example.com", phone_number: "034", password: "password123", role: "manager" }
        }
      }.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "still lets a vehicle owner sign up" do
      post "/api/v1/auth/register", params: {
        user: { first_name: "X", last_name: "Y", email: "proprio@example.com", phone_number: "034", password: "password123", role: "vehicle_owner" }
      }
      expect(response).to have_http_status(:created)
    end
  end

  describe "POST /api/v1/auth/quick_demo_login" do
    before { User.create!(first_name: "M", last_name: "G", email: "demo@example.com", phone_number: "034", password: "password123", role: "manager") }

    it "opens a demo account when demos are enabled" do
      post "/api/v1/auth/quick_demo_login", params: { role: "manager" }
      expect(response).to have_http_status(:ok)
    end

    it "does not exist when demos are disabled" do
      allow(Rails.configuration.x).to receive(:demo_login).and_return(false)

      post "/api/v1/auth/quick_demo_login", params: { role: "manager" }
      expect(response).to have_http_status(:not_found)
      expect(response.body).to be_blank
    end
  end

  describe "POST /api/v1/auth/login" do
    let!(:user) { User.create!(first_name: "A", last_name: "B", email: "login@example.com", phone_number: "034", password: "password123", role: "passenger") }

    it "logs in with correct credentials" do
      post "/api/v1/auth/login", params: { email: "login@example.com", password: "password123" }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["token"]).to be_present
    end

    it "rejects invalid password" do
      post "/api/v1/auth/login", params: { email: "login@example.com", password: "wrong" }

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
