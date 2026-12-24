require "rails_helper"

RSpec.describe User, type: :model do
  it "is valid with valid attributes" do
    user = User.new(
      first_name: "Jean",
      last_name: "Rakoto",
      phone_number: "+261 34 00 000 00",
      password: "password123",
      role: "passenger"
    )
    expect(user).to be_valid
  end

  it "identifies one account whatever way the mobile number is typed" do
    user = User.create!(first_name: "A", last_name: "B", phone_number: "034 12 345 67", password: "password123")

    expect(user.phone_number).to eq("+261341234567")
    [ "0341234567", "+261 34 12 345 67", "00261341234567", "34.12.345.67" ].each do |saisie|
      expect(User.find_by_phone(saisie)).to eq(user)
      expect(User.new(first_name: "C", last_name: "D", phone_number: saisie, password: "password123")).not_to be_valid
    end
  end

  it "refuses what is not a mobile number" do
    [ nil, "", "034", "abc", "020 22 123 45" ].each do |saisie|
      user = User.new(first_name: "A", last_name: "B", phone_number: saisie, password: "password123")
      expect(user).not_to be_valid
      expect(user.errors[:base].first).to include("Numéro de mobile invalide")
    end
  end

  it "validates role inclusion" do
    invalid_user = User.new(role: "super_admin")
    expect(invalid_user).not_to be_valid
    expect(invalid_user.errors[:role]).to be_present
  end

  it "returns full name" do
    user = User.new(first_name: "Faly", last_name: "Rasoa")
    expect(user.full_name).to eq("Faly Rasoa")
  end
end
