require "rails_helper"

RSpec.describe User, type: :model do
  it "is valid with valid attributes" do
    user = User.new(
      first_name: "Jean",
      last_name: "Rakoto",
      email: "jean@example.com",
      phone_number: "+261 34 00 000 00",
      password: "password123",
      role: "passenger"
    )
    expect(user).to be_valid
  end

  it "validates email uniqueness and format" do
    User.create!(first_name: "A", last_name: "B", email: "unique@example.com", phone_number: "123", password: "pass", role: "passenger")
    duplicate = User.new(first_name: "C", last_name: "D", email: "unique@example.com", phone_number: "456", password: "pass", role: "passenger")
    expect(duplicate).not_to be_valid
  end

  it "validates role inclusion" do
    invalid_user = User.new(email: "bad@example.com", role: "super_admin")
    expect(invalid_user).not_to be_valid
    expect(invalid_user.errors[:role]).to be_present
  end

  it "returns full name" do
    user = User.new(first_name: "Faly", last_name: "Rasoa")
    expect(user.full_name).to eq("Faly Rasoa")
  end
end
