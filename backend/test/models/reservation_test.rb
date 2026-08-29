require "test_helper"

class ReservationTest < ActiveSupport::TestCase
  setup do
    @manager = User.create!(first_name: "Mgr", last_name: "Test", email: "mgr_test@taxi.mg", phone_number: "0340000000", password: "password", role: "manager")
    @owner = User.create!(first_name: "Own", last_name: "Test", email: "own_test@taxi.mg", phone_number: "0320000000", password: "password", role: "vehicle_owner")
    @vehicle = Vehicle.create!(owner: @owner, registration_number: "1234 TEST", brand: "Benz", model: "Sprinter", vehicle_type: "sprinter_19", total_seats: 19)
    @trip = Trip.create!(vehicle: @vehicle, created_by: @manager, departure_city: "Tana", arrival_city: "Tamatave", departure_time: 1.day.from_now, price_per_seat: 50000)
  end

  test "calculates 30 percent deposit and 70 percent remaining" do
    res = @trip.reservations.create!(seat_number: "1", passenger_name: "Jean", passenger_phone: "0341111111")
    assert_equal 50000.0, res.total_amount.to_f
    assert_equal 15000.0, res.deposit_amount.to_f
    assert_equal 35000.0, res.remaining_amount.to_f
    assert res.booking_code.start_with?("TB-")
  end

  test "prevents duplicate seat booking on the same trip" do
    res1 = @trip.reservations.create!(seat_number: "2", passenger_name: "Jean", passenger_phone: "0341111111")
    assert res1.persisted?

    res2 = @trip.reservations.build(seat_number: "2", passenger_name: "Paul", passenger_phone: "0322222222")
    assert_not res2.save
    assert res2.errors[:seat_number].present?
  end

  test "confirm_deposit creates payment and updates status" do
    res = @trip.reservations.create!(seat_number: "5", passenger_name: "Jean", passenger_phone: "0341111111")
    res.confirm_deposit!(payment_method: "mvola")

    assert_equal "confirmed", res.status
    assert_equal "deposit_paid", res.payment_status
    assert_equal 1, res.payments.count
    assert_equal 15000.0, res.payments.first.amount.to_f
    assert_equal "deposit_30", res.payments.first.payment_type
  end
end
