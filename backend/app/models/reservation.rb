class Reservation < ApplicationRecord
  belongs_to :trip
  belongs_to :user, optional: true
  has_many :payments, dependent: :destroy

  STATUSES = %w[pending confirmed boarded cancelled].freeze
  PAYMENT_STATUSES = %w[pending_deposit deposit_paid fully_paid refunded].freeze

  validates :seat_number, :passenger_name, :passenger_phone, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :payment_status, inclusion: { in: PAYMENT_STATUSES }
  validates :booking_code, presence: true, uniqueness: true
  validate :seat_must_be_available, on: :create

  before_validation :compute_amounts, on: :create
  before_validation :generate_booking_code, on: :create

  def confirm_deposit!(payment_method: "mvola", transaction_ref: nil, collected_by: nil)
    transaction do
      update!(
        status: "confirmed",
        payment_status: "deposit_paid"
      )
      payments.create!(
        amount: deposit_amount,
        payment_type: "deposit_30",
        payment_method: payment_method,
        transaction_ref: transaction_ref || "DEP-#{SecureRandom.hex(4).upcase}",
        collected_by: collected_by,
        status: "completed"
      )
    end
  end

  def collect_remaining_and_board!(payment_method: "cash", collected_by: nil, transaction_ref: nil)
    transaction do
      update!(
        status: "boarded",
        payment_status: "fully_paid"
      )
      payments.create!(
        amount: remaining_amount,
        payment_type: "remaining_70",
        payment_method: payment_method,
        transaction_ref: transaction_ref || "BAL-#{SecureRandom.hex(4).upcase}",
        collected_by: collected_by,
        status: "completed"
      )
    end
  end

  private

  def compute_amounts
    if trip.present?
      self.total_amount ||= trip.price_per_seat
      self.deposit_amount = (total_amount * 0.30).round(2)
      self.remaining_amount = (total_amount - deposit_amount).round(2)
    end
  end

  def generate_booking_code
    return if booking_code.present?

    loop do
      self.booking_code = "TB-#{SecureRandom.alphanumeric(6).upcase}"
      break unless Reservation.exists?(booking_code: booking_code)
    end
  end

  def seat_must_be_available
    return unless trip.present? && seat_number.present?

    already_taken = trip.reservations
                        .where(seat_number: seat_number)
                        .where.not(status: "cancelled")
                        .exists?

    if already_taken
      errors.add(:seat_number, "La place #{seat_number} est déjà réservée pour ce voyage")
    end
  end
end
