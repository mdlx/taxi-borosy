require "rails_helper"

RSpec.describe Reservation, type: :model do
  let(:manager) { User.create!(first_name: "Manager", last_name: "Test", email: "mgr@test.mg", phone_number: "0340000000", password: "password", role: "manager") }
  let(:owner) { User.create!(first_name: "Owner", last_name: "Test", email: "own@test.mg", phone_number: "0320000000", password: "password", role: "vehicle_owner") }
  let(:vehicle) { Vehicle.create!(owner: owner, registration_number: "5678 TAC", brand: "VW", model: "Crafter", vehicle_type: "sprinter_19") }
  let(:trip) { Trip.create!(vehicle: vehicle, created_by: manager, departure_city: "Antananarivo", arrival_city: "Toamasina", departure_time: 1.day.from_now, price_per_seat: 50000) }

  describe "amounts computation" do
    it "calculates exactly 30% advance deposit and 70% remaining balance" do
      res = trip.reservations.create!(
        seat_number: "1",
        passenger_name: "Hery Rajaonarimampianina",
        passenger_phone: "+261 34 11 222 33"
      )

      expect(res).to be_valid
      expect(res.total_amount).to eq(50000.0)
      expect(res.deposit_amount).to eq(15000.0)
      expect(res.remaining_amount).to eq(35000.0)
      expect(res.booking_code).to match(/^TB-[A-Z0-9]{6}$/)
      expect(res.status).to eq("pending")
      expect(res.payment_status).to eq("pending_deposit")
    end
  end

  describe "seat availability and double booking prevention" do
    it "prevents duplicate seat reservations on the same trip" do
      res1 = trip.reservations.create!(
        seat_number: "4",
        passenger_name: "Passenger 1",
        passenger_phone: "+261 34 11 111 11"
      )
      expect(res1).to be_persisted

      res2 = trip.reservations.build(
        seat_number: "4",
        passenger_name: "Passenger 2",
        passenger_phone: "+261 34 22 222 22"
      )
      expect(res2).not_to be_valid
      expect(res2.errors[:seat_number]).to be_present
    end
  end

  describe "payment and checkin workflow" do
    let!(:res) do
      trip.reservations.create!(
        seat_number: "2",
        passenger_name: "Koto Raymond",
        passenger_phone: "+261 32 99 888 77"
      )
    end

    it "confirms 30% deposit payment and transitions status" do
      res.confirm_deposit!(payment_method: "mvola", transaction_ref: "MV-123456")

      expect(res.reload.status).to eq("confirmed")
      expect(res.payment_status).to eq("deposit_paid")
      expect(res.payments.count).to eq(1)

      payment = res.payments.first
      expect(payment.amount).to eq(15000.0)
      expect(payment.payment_type).to eq("deposit_30")
      expect(payment.payment_method).to eq("mvola")
      expect(payment.transaction_ref).to eq("MV-123456")
    end

    it "collects 70% remaining balance at gate and marks passenger boarded" do
      res.confirm_deposit!(payment_method: "mvola")
      res.collect_remaining_and_board!(payment_method: "cash", collected_by: manager, transaction_ref: "CASH-001")

      expect(res.reload.status).to eq("boarded")
      expect(res.payment_status).to eq("fully_paid")
      expect(res.payments.count).to eq(2)

      remaining_payment = res.payments.last
      expect(remaining_payment.amount).to eq(35000.0)
      expect(remaining_payment.payment_type).to eq("remaining_70")
      expect(remaining_payment.payment_method).to eq("cash")
      expect(remaining_payment.collected_by).to eq(manager)
    end
  end
end
