require "rails_helper"

RSpec.describe "Api::V1::Checkin", type: :request do
  let!(:manager) { User.create!(first_name: "Chef", last_name: "Gare", phone_number: "+261347000008", password: "password", role: "manager") }
  let!(:owner) { User.create!(first_name: "Owner", last_name: "Car", phone_number: "+261347000009", password: "password", role: "vehicle_owner") }
  let!(:vehicle) { Vehicle.create!(owner: owner, registration_number: "1111 TAA", brand: "Toyota", model: "HiAce", vehicle_type: "minibus_16") }
  let!(:trip) { Trip.create!(vehicle: vehicle, created_by: manager, departure_city: "Antananarivo", arrival_city: "Antsirabe", departure_time: 1.day.from_now, price_per_seat: 30000) }
  let(:manager_token) { JsonWebToken.encode(user_id: manager.id) }

  let!(:reservation) do
    trip.reservations.create!(seat_number: "3", passenger_name: "Rakoto", passenger_phone: "0345555555")
  end

  describe "POST /api/v1/checkin/collect_remaining" do
    it "collects the full fare and boards the passenger" do
      post "/api/v1/checkin/collect_remaining",
           params: { reservation_id: reservation.id, payment_method: "cash" },
           headers: { "Authorization" => "Bearer #{manager_token}" }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["reservation"]["status"]).to eq("boarded")
      expect(json["reservation"]["payment_status"]).to eq("fully_paid")
      expect(json["reservation"]["amount_due"]).to eq(0.0)
      expect(reservation.payments.sum(:amount)).to eq(30000)
    end

    def encaisser(**options)
      post "/api/v1/checkin/collect_remaining",
           params: { reservation_id: reservation.id, payment_method: "cash", **options },
           headers: { "Authorization" => "Bearer #{manager_token}" }
    end

    it "never collects the same fare twice" do
      encaisser
      encaisser

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["error"]).to include("déjà à bord")
      expect(reservation.payments.count).to eq(1)
    end

    it "refuses a cancelled ticket" do
      reservation.cancel!
      encaisser

      expect(response).to have_http_status(:unprocessable_entity)
      expect(reservation.reload.status).to eq("cancelled")
    end

    it "can collect without boarding, then board without collecting again" do
      encaisser(board: false)
      expect(response).to have_http_status(:ok)
      expect(reservation.reload.status).to eq("confirmed")

      encaisser(board: false)
      expect(response).to have_http_status(:unprocessable_entity)

      encaisser
      expect(response).to have_http_status(:ok)
      expect(reservation.reload.status).to eq("boarded")
      expect(reservation.payments.count).to eq(1)
    end

    it "only collects the balance of a ticket sold when deposits existed" do
      reservation.update!(status: "confirmed", payment_status: "deposit_paid", deposit_amount: 9000, remaining_amount: 21000)
      encaisser

      expect(reservation.payments.sum(:amount)).to eq(21000)
    end
  end
end
