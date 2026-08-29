class Payment < ApplicationRecord
  belongs_to :reservation
  belongs_to :collected_by, class_name: "User", optional: true

  PAYMENT_TYPES = %w[deposit_30 remaining_70 full].freeze
  METHODS = %w[mvola orange_money airtel_money cash card].freeze

  validates :amount, numericality: { greater_than: 0 }
  validates :payment_type, inclusion: { in: PAYMENT_TYPES }
  validates :payment_method, inclusion: { in: METHODS }
  validates :status, presence: true
end
