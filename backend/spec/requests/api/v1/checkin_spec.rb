require "rails_helper"

RSpec.describe "Api::V1::Checkin", type: :request do
  let!(:manager) { User.create!(first_name: "Chef", last_name: "Gare", email: "chef@taxi.mg", phone_number: "0340000000", password: "password", role: "manager") }
  let!(:owner) { User.create!(first_name: "Owner", last_name: "Car", email: "car@taxi.mg", phone_number: "0320000000", password: "password", role: "vehicle_owner") }
  let!(:vehicle) { Vehicle.create!(owner: owner, registration_number: "1111 TAA", brand: "Toyota", model: "HiAce", vehicle_type: "minibus_16") }
  let!(:trip) { Trip.create!(vehicle: vehicle, created_by: manager, departure_city: "Antananarivo", arrival_city: "Antsirabe", departure_time: 1.day.from_now, price_per_seat: 30000) }
  let(:manager_token) { JsonWebToken.encode(user_id: manager.id) }

  let!(:reservation) do
    res = trip.reservations.create!(seat_number: "3", passenger_name: "Rakoto", passenger_phone: "0345555555")
    res.confirm_deposit!(payment_method: "orange_money")
    res
  end

  describe "POST /api/v1/checkin/collect_remaining" do
    it "collects 70% balance at gate and boards passenger" do
      post "/api/v1/checkin/collect_remaining",
           params: { reservation_id: reservation.id, payment_method: "cash" },
           headers: { "Authorization" => "Bearer #{manager_token}" }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["reservation"]["status"]).to eq("boarded")
      expect(json["reservation"]["payment_status"]).to eq("fully_paid")
    end

    def encaisser
      post "/api/v1/checkin/collect_remaining",
           params: { reservation_id: reservation.id, payment_method: "cash" },
           headers: { "Authorization" => "Bearer #{manager_token}" }
    end

    it "never collects the same balance twice" do
      encaisser
      encaisser

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["error"]).to include("déjà été encaissé")
      expect(reservation.payments.where(payment_type: "remaining_70").count).to eq(1)
    end

    it "refuses a cancelled ticket" do
      reservation.cancel!
      encaisser

      expect(response).to have_http_status(:unprocessable_entity)
      expect(reservation.reload.status).to eq("cancelled")
    end

    it "refuses a ticket whose deposit was never paid" do
      reservation.update!(status: "pending", payment_status: "pending_deposit")
      encaisser

      expect(response).to have_http_status(:unprocessable_entity)
      expect(reservation.reload.status).to eq("pending")
    end
  end
end
