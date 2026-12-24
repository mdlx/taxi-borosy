class Reservation < ApplicationRecord
  # Opération que l'état du billet interdit ; le message est destiné à l'écran.
  class OperationRefusee < StandardError; end

  belongs_to :trip
  belongs_to :user, optional: true
  has_many :payments, dependent: :destroy

  STATUSES = %w[pending confirmed boarded cancelled].freeze
  PAYMENT_STATUSES = %w[pending_deposit deposit_paid fully_paid refunded].freeze

  validates :seat_number, :passenger_name, :passenger_phone, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :payment_status, inclusion: { in: PAYMENT_STATUSES }
  validates :booking_code, presence: true, uniqueness: true
  validate :trip_must_be_open, on: :create
  validate :seat_must_exist, on: :create
  validate :seat_must_be_available, on: :create

  before_validation :compute_amounts, on: :create
  before_validation :generate_booking_code, on: :create

  # Les trois opérations ci-dessous verrouillent la ligne avant d'en vérifier
  # l'état : deux appels simultanés ne peuvent pas passer le même contrôle.
  def confirm_deposit!(payment_method: "mvola", transaction_ref: nil, collected_by: nil)
    with_lock do
      refuser!("reservation_cancelled") if status == "cancelled"
      refuser!("deposit_already_paid") unless payment_status == "pending_deposit"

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
    with_lock do
      refuser!("reservation_cancelled") if status == "cancelled"
      refuser!("balance_already_paid") if status == "boarded" || payment_status == "fully_paid"
      refuser!("deposit_not_paid") unless payment_status == "deposit_paid"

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

  def cancel!
    with_lock do
      refuser!("already_boarded") if status == "boarded"

      update!(status: "cancelled")
    end
  end

  private

  def refuser!(cle)
    raise OperationRefusee, I18n.t("errors.#{cle}")
  end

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

  def trip_must_be_open
    return if trip.blank? || trip.reservable?

    errors.add(:base, I18n.t("errors.trip_closed"))
  end

  def seat_must_exist
    return if trip&.vehicle.blank? || seat_number.blank?
    return if trip.vehicle.places_vendables.include?(seat_number)

    errors.add(:base, I18n.t("errors.seat_unknown", seat: seat_number))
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
