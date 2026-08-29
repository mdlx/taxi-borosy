class Trip < ApplicationRecord
  belongs_to :vehicle
  belongs_to :created_by, class_name: "User"
  has_many :reservations, dependent: :destroy
  has_many :parcels, dependent: :nullify

  STATUSES = %w[scheduled boarding in_transit completed cancelled].freeze

  validates :departure_city, :arrival_city, :departure_time, :price_per_seat, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :price_per_seat, numericality: { greater_than: 0 }

  scope :active_departures, -> { where.not(status: "cancelled").order(departure_time: :asc) }

  def active_reservations
    reservations.where(status: %w[pending confirmed boarded])
  end

  def available_seats_count
    total = vehicle&.total_seats || 0
    reserved = active_reservations.count
    [total - reserved, 0].max
  end

  def seat_status_map
    res_map = {}
    active_reservations.each do |res|
      res_map[res.seat_number] = {
        reservation_id: res.id,
        seat_number: res.seat_number,
        status: res.status, # pending, confirmed, boarded
        payment_status: res.payment_status,
        passenger_name: res.passenger_name,
        passenger_phone: res.passenger_phone,
        deposit_amount: res.deposit_amount,
        remaining_amount: res.remaining_amount
      }
    end
    res_map
  end
end
