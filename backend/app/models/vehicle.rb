class Vehicle < ApplicationRecord
  belongs_to :owner, class_name: "User"
  has_many :trips, dependent: :destroy

  VEHICLE_TYPES = %w[sprinter_19 minibus_16 suv_7 custom].freeze
  STATUSES = %w[active maintenance inactive].freeze

  validates :registration_number, presence: true, uniqueness: { case_sensitive: false }
  validates :brand, :model, presence: true
  validates :vehicle_type, inclusion: { in: VEHICLE_TYPES }
  validates :status, inclusion: { in: STATUSES }
  validates :total_seats, numericality: { greater_than: 0 }

  before_validation :set_default_seat_layout, on: :create

  def self.default_layout_for(type)
    case type
    when "sprinter_19"
      {
        rows: 6,
        columns: 4,
        type: "sprinter_19",
        seats: [
          { number: "1", row: 0, col: 2, label: "Place 1 (Avant)" },
          { number: "2", row: 0, col: 3, label: "Place 2 (Avant Fenêtre)" },
          { number: "3", row: 1, col: 0, label: "Place 3 (Fenêtre G)" },
          { number: "4", row: 1, col: 2, label: "Place 4 (Milieu)" },
          { number: "5", row: 1, col: 3, label: "Place 5 (Fenêtre D)" },
          { number: "6", row: 2, col: 0, label: "Place 6 (Fenêtre G)" },
          { number: "7", row: 2, col: 2, label: "Place 7 (Milieu)" },
          { number: "8", row: 2, col: 3, label: "Place 8 (Fenêtre D)" },
          { number: "9", row: 3, col: 0, label: "Place 9 (Fenêtre G)" },
          { number: "10", row: 3, col: 2, label: "Place 10 (Milieu)" },
          { number: "11", row: 3, col: 3, label: "Place 11 (Fenêtre D)" },
          { number: "12", row: 4, col: 0, label: "Place 12 (Fenêtre G)" },
          { number: "13", row: 4, col: 2, label: "Place 13 (Milieu)" },
          { number: "14", row: 4, col: 3, label: "Place 14 (Fenêtre D)" },
          { number: "15", row: 5, col: 0, label: "Place 15 (Fond G)" },
          { number: "16", row: 5, col: 1, label: "Place 16 (Fond G-M)" },
          { number: "17", row: 5, col: 2, label: "Place 17 (Fond Milieu)" },
          { number: "18", row: 5, col: 3, label: "Place 18 (Fond D-M)" },
          { number: "19", row: 5, col: 4, label: "Place 19 (Fond D)" }
        ],
        driver: { row: 0, col: 0, label: "Chauffeur" }
      }
    when "minibus_16"
      {
        rows: 5,
        columns: 4,
        type: "minibus_16",
        seats: (1..16).map do |i|
          row = ((i - 1) / 3) + 1
          col = (i - 1) % 3
          col = col + 1 if col >= 1 # laisse couloir
          { number: i.to_s, row: row, col: col, label: "Place #{i}" }
        end,
        driver: { row: 0, col: 0, label: "Chauffeur" }
      }
    when "suv_7"
      {
        rows: 3,
        columns: 3,
        type: "suv_7",
        seats: [
          { number: "1", row: 0, col: 2, label: "Avant Passager" },
          { number: "2", row: 1, col: 0, label: "Rang 2 Gauche" },
          { number: "3", row: 1, col: 1, label: "Rang 2 Milieu" },
          { number: "4", row: 1, col: 2, label: "Rang 2 Droite" },
          { number: "5", row: 2, col: 0, label: "Rang 3 Gauche" },
          { number: "6", row: 2, col: 1, label: "Rang 3 Milieu" },
          { number: "7", row: 2, col: 2, label: "Rang 3 Droite" }
        ],
        driver: { row: 0, col: 0, label: "Chauffeur" }
      }
    else
      {
        rows: 4,
        columns: 4,
        type: "custom",
        seats: (1..total_seats).map { |i| { number: i.to_s, row: (i-1)/4, col: (i-1)%4, label: "Place #{i}" } },
        driver: { row: 0, col: 0, label: "Chauffeur" }
      }
    end
  end

  private

  def set_default_seat_layout
    if seat_layout.blank? || seat_layout == {}
      self.seat_layout = Vehicle.default_layout_for(vehicle_type)
      self.total_seats = seat_layout["seats"]&.length || total_seats
    end
  end
end
