require "rails_helper"

RSpec.describe Trip, type: :model do
  let(:manager) { User.create!(first_name: "Chef", last_name: "Gare", email: "chef@test.mg", phone_number: "0340000100", password: "password", role: "manager") }
  let(:owner) { User.create!(first_name: "Prop", last_name: "Test", email: "prop@test.mg", phone_number: "0320000100", password: "password", role: "vehicle_owner") }
  let(:vehicle) { Vehicle.create!(owner: owner, registration_number: "1111 TAA", brand: "Mercedes-Benz", model: "Sprinter 313", vehicle_type: "sprinter_19") }

  def depart(**attrs)
    Trip.new({
      vehicle: vehicle,
      created_by: manager,
      departure_city: "Antananarivo",
      arrival_city: "Toamasina",
      departure_time: 1.day.from_now,
      price_per_seat: 45_000
    }.merge(attrs))
  end

  it "accepts a well-formed departure" do
    expect(depart).to be_valid
  end

  describe "timing" do
    it "refuses a departure already in the past" do
      trip = depart(departure_time: 2.hours.ago)
      expect(trip).not_to be_valid
      expect(trip.errors[:base]).to include("La date de départ est déjà passée")
    end

    it "still allows an existing departure to be updated once it has left" do
      trip = depart(departure_time: 1.hour.from_now)
      trip.save!
      travel_to 3.hours.from_now do
        expect(trip.update(status: "in_transit")).to be(true)
      end
    end

    it "refuses an arrival before the departure" do
      trip = depart(estimated_arrival_time: 1.day.from_now - 1.hour)
      expect(trip).not_to be_valid
      expect(trip.errors[:base]).to include("L'heure d'arrivée doit suivre l'heure de départ")
    end

    it "refuses an implausible duration, which is a mistyped date" do
      trip = depart(estimated_arrival_time: 5.days.from_now)
      expect(trip).not_to be_valid
      expect(trip.errors[:base].first).to include("48 h")
    end
  end

  describe "route" do
    it "refuses a departure and an arrival in the same city" do
      trip = depart(arrival_city: "antananarivo")
      expect(trip).not_to be_valid
      expect(trip.errors[:base]).to include("La ville d'arrivée doit différer de la ville de départ")
    end

    it "trims and collapses the spaces typed in city names" do
      trip = depart(departure_city: "  Antananarivo  ", arrival_city: "Fort  Dauphin")
      trip.valid?
      expect(trip.departure_city).to eq("Antananarivo")
      expect(trip.arrival_city).to eq("Fort Dauphin")
    end
  end

  describe "fare" do
    it "refuses a fare whose 30 % deposit falls under the mobile money floor" do
      trip = depart(price_per_seat: 900)
      expect(trip).not_to be_valid
      expect(trip.errors[:base].first).to include("1000 Ar")
    end

    it "accepts the floor itself" do
      expect(depart(price_per_seat: 1_000)).to be_valid
    end
  end

  describe "vehicle availability" do
    it "refuses a vehicle out of service" do
      vehicle.update!(status: "maintenance")
      trip = depart
      expect(trip).not_to be_valid
      expect(trip.errors[:base].first).to include("en maintenance")
    end

    it "refuses a second departure overlapping the first" do
      depart(departure_time: 1.day.from_now.change(hour: 7)).save!

      trip = depart(departure_time: 1.day.from_now.change(hour: 10), arrival_city: "Mahajanga")
      expect(trip).not_to be_valid
      expect(trip.errors[:base].first).to include("déjà engagé")
    end

    it "accepts a departure once the previous one is over" do
      depart(departure_time: 1.day.from_now.change(hour: 7)).save!

      trip = depart(departure_time: 1.day.from_now.change(hour: 14), arrival_city: "Mahajanga")
      expect(trip).to be_valid
    end

    it "frees the vehicle again when the first departure is cancelled" do
      premier = depart(departure_time: 1.day.from_now.change(hour: 7))
      premier.save!
      premier.update!(status: "cancelled")

      trip = depart(departure_time: 1.day.from_now.change(hour: 10), arrival_city: "Mahajanga")
      expect(trip).to be_valid
    end

    it "does not count itself as a conflict when being rescheduled" do
      trip = depart(departure_time: 1.day.from_now.change(hour: 7))
      trip.save!
      expect(trip.update(departure_time: 1.day.from_now.change(hour: 8))).to be(true)
    end

    it "uses the stated arrival time rather than the assumed duration" do
      depart(
        departure_time: 1.day.from_now.change(hour: 7),
        estimated_arrival_time: 1.day.from_now.change(hour: 9)
      ).save!

      trip = depart(departure_time: 1.day.from_now.change(hour: 10), arrival_city: "Mahajanga")
      expect(trip).to be_valid
    end
  end
end
