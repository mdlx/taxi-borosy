class Reservation < ApplicationRecord
  # Opération que l'état du billet interdit ; le message est destiné à l'écran.
  class OperationRefusee < StandardError; end

  belongs_to :trip
  belongs_to :user, optional: true
  has_many :payments, dependent: :destroy

  STATUSES = %w[pending confirmed boarded cancelled].freeze
  # deposit_paid ne se crée plus : l'acompte est désactivé. L'état subsiste pour
  # les billets vendus avant, dont le solde reste à encaisser.
  PAYMENT_STATUSES = %w[unpaid deposit_paid fully_paid refunded].freeze

  validates :seat_number, :passenger_name, :passenger_phone, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :payment_status, inclusion: { in: PAYMENT_STATUSES }
  validates :booking_code, presence: true, uniqueness: true
  validate :trip_must_be_open, on: :create
  validate :seat_must_exist, on: :create
  validate :seat_must_be_available, on: :create

  before_validation :compute_amounts, on: :create
  before_validation { self.passenger_phone = PhoneNumber.tidy(passenger_phone) }
  before_validation :generate_booking_code, on: :create

  scope :actives, -> { where.not(status: "cancelled") }

  # Ces deux sommes s'appliquent à n'importe quelle sélection de billets.
  def self.total_encaisse
    where(payment_status: %w[deposit_paid fully_paid]).sum(:deposit_amount) +
      where(payment_status: "fully_paid").sum(:remaining_amount)
  end

  def self.total_a_encaisser
    actives.where(payment_status: "unpaid").sum(:total_amount) +
      actives.where(payment_status: "deposit_paid").sum(:remaining_amount)
  end

  # Les remboursements sortent aussi de la caisse : comptés à part, ils
  # montrent ce qui a été rendu sans effacer ce qui avait été encaissé.
  def self.total_rembourse
    Payment.where(reservation_id: all, payment_type: "refund").sum(:amount)
  end

  def amount_due
    return 0 if status == "cancelled"

    case payment_status
    when "unpaid" then total_amount
    when "deposit_paid" then remaining_amount
    else 0
    end
  end

  def amount_paid
    case payment_status
    when "fully_paid" then total_amount
    when "deposit_paid" then deposit_amount
    else 0
    end
  end

  # Encaisse ce qui reste dû et, si demandé, embarque. Un billet déjà payé
  # s'embarque sans nouvel encaissement. La ligne est verrouillée avant d'en
  # vérifier l'état : deux appels simultanés n'encaissent qu'une fois.
  def encaisser!(payment_method: "cash", collected_by: nil, transaction_ref: nil, embarquer: false)
    with_lock do
      refuser!("reservation_cancelled") if status == "cancelled"
      refuser!("already_aboard") if status == "boarded"

      du = amount_due
      refuser!("already_paid") if du.zero? && !embarquer

      if du.positive?
        payments.create!(
          amount: du,
          payment_type: payment_status == "unpaid" ? "full" : "remaining_70",
          payment_method: payment_method,
          transaction_ref: transaction_ref.presence || "GUICHET-#{SecureRandom.hex(4).upcase}",
          collected_by: collected_by,
          status: "completed"
        )
      end
      update!(status: embarquer ? "boarded" : "confirmed", payment_status: "fully_paid")
    end
  end

  # Renvoie la somme à rendre au voyageur.
  #
  # Trois règles tiennent ici : un billet déjà embarqué ne s'annule pas ; un
  # voyageur n'annule plus après le départ (le guichet, si — il libère la
  # place d'un absent) ; et la somme rendue reste écrite, sans quoi la caisse
  # ne pourrait jamais prouver qui a rendu quoi.
  def cancel!(agent: nil, embarquement_annule: false)
    with_lock do
      refuser!("already_boarded") if status == "boarded" && !embarquement_annule
      refuser!("already_cancelled") if status == "cancelled"
      # `agent` absent = appel interne (console, tâche) : aucun voyageur à
      # protéger. Présent et non manager = le passager lui-même, qui n'annule
      # plus après le départ.
      refuser!("too_late_to_cancel") if agent && !agent.manager? && trip.parti?

      rembourse = amount_paid
      if rembourse.positive?
        payments.create!(
          amount: rembourse,
          payment_type: "refund",
          payment_method: dernier_encaissement&.payment_method || "cash",
          transaction_ref: "REMBOURSEMENT-#{SecureRandom.hex(4).upcase}",
          collected_by: agent,
          status: "completed"
        )
      end
      update!(status: "cancelled", payment_status: rembourse.positive? ? "refunded" : payment_status)
      rembourse
    end
  end

  private

  def refuser!(cle)
    raise OperationRefusee, I18n.t("errors.#{cle}")
  end

  # Le moyen de paiement d'origine : on rend par la voie qui a encaissé.
  def dernier_encaissement
    payments.where.not(payment_type: "refund").order(created_at: :desc).first
  end

  def compute_amounts
    if trip.present?
      self.total_amount ||= trip.price_per_seat
      self.deposit_amount = 0
      self.remaining_amount = total_amount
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
