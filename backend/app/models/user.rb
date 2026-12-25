class User < ApplicationRecord
  has_secure_password

  ROLES = %w[passenger vehicle_owner manager].freeze
  # Un chef de gare encaisse et voit tous les manifestes : son compte ne se
  # crée pas depuis l'inscription publique.
  ROLES_INSCRIPTION = %w[passenger vehicle_owner].freeze

  has_many :vehicles, foreign_key: :owner_id, dependent: :destroy
  has_many :reservations, dependent: :nullify
  has_many :created_trips, class_name: "Trip", foreign_key: :created_by_id, dependent: :nullify
  has_many :registered_parcels, class_name: "Parcel", foreign_key: :registered_by_id, dependent: :nullify
  has_many :collected_payments, class_name: "Payment", foreign_key: :collected_by_id, dependent: :nullify

  before_validation { self.phone_number = PhoneNumber.tidy(phone_number) }

  validates :first_name, :last_name, presence: true
  validates :password, length: { minimum: 8 }, allow_nil: true
  validate :mobile_valide_et_libre
  validates :role, presence: true, inclusion: { in: ROLES }

  def full_name
    "#{first_name} #{last_name}".strip
  end

  def passenger?
    role == "passenger"
  end

  def vehicle_owner?
    role == "vehicle_owner"
  end

  def manager?
    role == "manager"
  end

  def self.find_by_phone(saisie)
    numero = PhoneNumber.normalize(saisie)
    numero && find_by(phone_number: numero)
  end

  private

  def mobile_valide_et_libre
    if PhoneNumber.normalize(phone_number).nil?
      errors.add(:base, I18n.t("errors.phone_invalid"))
    elsif User.where(phone_number: phone_number).where.not(id: id).exists?
      errors.add(:base, I18n.t("errors.phone_taken"))
    end
  end
end
