require "rails_helper"

RSpec.describe Reservation, type: :model do
  let(:manager) { User.create!(first_name: "Manager", last_name: "Test", phone_number: "+261347000013", password: "password", role: "manager") }
  let(:owner) { User.create!(first_name: "Owner", last_name: "Test", phone_number: "+261347000014", password: "password", role: "vehicle_owner") }
  let(:vehicle) { Vehicle.create!(owner: owner, registration_number: "5678 TAC", brand: "VW", model: "Crafter", vehicle_type: "sprinter_19") }
  let(:trip) { Trip.create!(vehicle: vehicle, created_by: manager, departure_city: "Antananarivo", arrival_city: "Toamasina", departure_time: 1.day.from_now, price_per_seat: 50000) }

  describe "amounts computation" do
    it "owes the full fare, without any deposit" do
      res = trip.reservations.create!(
        seat_number: "1",
        passenger_name: "Hery Rajaonarimampianina",
        passenger_phone: "+261 34 11 222 33"
      )

      expect(res).to be_valid
      expect(res.total_amount).to eq(50000.0)
      expect(res.amount_paid).to eq(0)
      expect(res.amount_due).to eq(50000.0)
      expect(res.booking_code).to match(/^TB-[A-Z0-9]{6}$/)
      expect(res.status).to eq("pending")
      expect(res.payment_status).to eq("unpaid")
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

    it "records the full fare and who collected it" do
      res.encaisser!(payment_method: "mvola", transaction_ref: "MV-123456", collected_by: manager)

      expect(res.reload).to have_attributes(status: "confirmed", payment_status: "fully_paid", amount_due: 0)
      expect(res.payments.sole).to have_attributes(
        amount: 50000, payment_type: "full", payment_method: "mvola", transaction_ref: "MV-123456", collected_by: manager
      )
    end

    it "collects and boards in one go" do
      res.encaisser!(embarquer: true)
      expect(res.reload).to have_attributes(status: "boarded", payment_status: "fully_paid")
    end
  end
end
