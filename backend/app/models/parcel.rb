class Parcel < ApplicationRecord
  belongs_to :trip, optional: true
  belongs_to :registered_by, class_name: "User"

  STATUSES = %w[registered loaded in_transit arrived delivered cancelled].freeze

  validates :sender_name, :sender_phone, :receiver_name, :receiver_phone, :origin_city, :destination_city, :price, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :price, numericality: { greater_than: 0 }
  validates :tracking_number, presence: true, uniqueness: true

  before_validation :generate_tracking_number, on: :create
  before_validation do
    self.sender_phone = PhoneNumber.tidy(sender_phone)
    self.receiver_phone = PhoneNumber.tidy(receiver_phone)
  end

  private

  def generate_tracking_number
    return if tracking_number.present?

    loop do
      self.tracking_number = "COLIS-#{SecureRandom.alphanumeric(8).upcase}"
      break unless Parcel.exists?(tracking_number: tracking_number)
    end
  end
end
