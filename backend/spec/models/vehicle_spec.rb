require "rails_helper"

RSpec.describe Vehicle, type: :model do
  let(:owner) { User.create!(first_name: "Owner", last_name: "Test", phone_number: "+261347000010", password: "password", role: "vehicle_owner") }

  it "generates default seat layout on creation for sprinter_19" do
    vehicle = Vehicle.create!(
      owner: owner,
      registration_number: "1234 TAB",
      brand: "Mercedes-Benz",
      model: "Sprinter 313",
      vehicle_type: "sprinter_19"
    )

    expect(vehicle).to be_valid
    expect(vehicle.total_seats).to eq(19)
    expect(vehicle.seat_layout).to be_present
    expect(vehicle.seat_layout["seats"].size).to eq(19)
    expect(vehicle.seat_layout["driver"]).to be_present
  end

  it "lays the sprinter out on four columns without a central aisle" do
    plan = Vehicle.default_layout_for("sprinter_19")

    expect(plan[:columns]).to eq(4)
    expect(plan[:aisle_after]).to be_nil
    expect(plan[:seats].map { |s| s[:col] }.uniq.sort).to eq([ 0, 1, 2, 3 ])
    expect(plan[:seats].count { |s| s[:row].zero? }).to eq(3)
  end

  it "counts only the seats that can be sold" do
    plan = Vehicle.default_layout_for("suv_7").deep_stringify_keys
    plan["seats"].first["state"] = "disabled"
    vehicle = Vehicle.create!(owner: owner, registration_number: "6060 TAZ", brand: "Nissan", model: "Patrol",
                              vehicle_type: "custom", total_seats: 50, seat_layout: plan)

    expect(vehicle.total_seats).to eq(6)
  end

  describe "#modifiable?" do
    let(:manager) { User.create!(first_name: "M", last_name: "T", phone_number: "+261347000011", password: "password", role: "manager") }
    let(:vehicle) { Vehicle.create!(owner: owner, registration_number: "9090 TAZ", brand: "VW", model: "Crafter", vehicle_type: "sprinter_19") }
    let(:trip) { Trip.create!(vehicle: vehicle, created_by: manager, departure_city: "Antananarivo", arrival_city: "Mahajanga", departure_time: 1.day.from_now, price_per_seat: 50000) }

    it "is modifiable while no ticket has been sold" do
      trip
      expect(vehicle).to be_modifiable
    end

    it "is locked as soon as a live reservation exists" do
      trip.reservations.create!(seat_number: "5", passenger_name: "Faly", passenger_phone: "+261 34 00 000 00")
      expect(vehicle).not_to be_modifiable
    end

    it "is released again once the reservation is cancelled" do
      res = trip.reservations.create!(seat_number: "5", passenger_name: "Faly", passenger_phone: "+261 34 00 000 00")
      res.update!(status: "cancelled")
      expect(vehicle).to be_modifiable
    end
  end
end
