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

  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :first_name, :last_name, :phone_number, presence: true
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
end
