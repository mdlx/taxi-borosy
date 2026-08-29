require "rails_helper"

RSpec.describe Vehicle, type: :model do
  let(:owner) { User.create!(first_name: "Owner", last_name: "Test", email: "owner@test.mg", phone_number: "0320000000", password: "password", role: "vehicle_owner") }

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
end
