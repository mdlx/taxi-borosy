require "test_helper"

class ReservationTest < ActiveSupport::TestCase
  setup do
    @manager = User.create!(first_name: "Mgr", last_name: "Test", phone_number: "+261347000017", password: "password", role: "manager")
    @owner = User.create!(first_name: "Own", last_name: "Test", phone_number: "+261347000018", password: "password", role: "vehicle_owner")
    @vehicle = Vehicle.create!(owner: @owner, registration_number: "1234 TEST", brand: "Benz", model: "Sprinter", vehicle_type: "sprinter_19", total_seats: 19)
    @trip = Trip.create!(vehicle: @vehicle, created_by: @manager, departure_city: "Tana", arrival_city: "Tamatave", departure_time: 1.day.from_now, price_per_seat: 50000)
  end

  test "owes the full fare" do
    res = @trip.reservations.create!(seat_number: "1", passenger_name: "Jean", passenger_phone: "0341111111")
    assert_equal 50000.0, res.total_amount.to_f
    assert_equal 0, res.deposit_amount
    assert_equal 50000.0, res.amount_due.to_f
    assert res.booking_code.start_with?("TB-")
  end

  test "prevents duplicate seat booking on the same trip" do
    res1 = @trip.reservations.create!(seat_number: "2", passenger_name: "Jean", passenger_phone: "0341111111")
    assert res1.persisted?

    res2 = @trip.reservations.build(seat_number: "2", passenger_name: "Paul", passenger_phone: "0322222222")
    assert_not res2.save
    assert res2.errors[:seat_number].present?
  end
end
