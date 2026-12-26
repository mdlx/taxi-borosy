class Vehicle < ApplicationRecord
  belongs_to :owner, class_name: "User"
  # Un véhicule porte l'historique de ses départs, de leurs billets et de
  # leurs paiements : on ne le supprime pas, on le sort de service.
  has_many :trips, dependent: :restrict_with_error

  VEHICLE_TYPES = %w[sprinter_19 minibus_16 suv_7 custom].freeze
  STATUSES = %w[active maintenance inactive].freeze

  validates :registration_number, presence: true, uniqueness: { case_sensitive: false }
  validates :brand, :model, presence: true
  validates :vehicle_type, inclusion: { in: VEHICLE_TYPES }
  validates :status, inclusion: { in: STATUSES }
  validates :total_seats, numericality: { greater_than: 0 }

  before_validation :set_default_seat_layout, on: :create
  before_validation :aligner_total_seats

  def self.default_layout_for(type)
    case type
    when "sprinter_19"
      # Sprinter et Crafter : quatre places de front, sans couloir central.
      # Le chauffeur occupe (0,0) ; la rangée avant porte donc trois places,
      # les quatre rangées suivantes en portent quatre : 3 + 16 = 19.
      {
        rows: 5,
        columns: 4,
        type: "sprinter_19",
        aisle_after: nil,
        seats: sequential_seats(rows: 5, columns: 4, count: 19),
        driver: { row: 0, col: 0, label: "Chauffeur" }
      }
    when "minibus_16"
      {
        rows: 5,
        columns: 4,
        type: "minibus_16",
        aisle_after: nil,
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
        aisle_after: nil,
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
        aisle_after: nil,
        seats: (1..total_seats).map { |i| { number: i.to_s, row: (i-1)/4, col: (i-1)%4, label: "Place #{i}" } },
        driver: { row: 0, col: 0, label: "Chauffeur" }
      }
    end
  end

  # Le plan de cabine porte les numéros de place déjà vendus : tant que des
  # billets courent, y toucher les rendrait faux. Un départ terminé ou annulé,
  # lui, ne bloque plus rien.
  def reservations_en_cours
    Reservation.joins(:trip)
               .where(trips: { vehicle_id: id })
               .where.not(status: "cancelled")
               .where.not(trips: { status: %w[completed cancelled] })
  end

  # Numéros réellement en vente : une place « hors service » figure sur le plan
  # mais ne se réserve pas.
  def places_vendables
    places = seat_layout.is_a?(Hash) ? seat_layout["seats"] : nil
    return (1..total_seats).map(&:to_s) if places.blank?

    places.reject { |place| place["state"] == "disabled" }.map { |place| place["number"].to_s }
  end

  def modifiable?
    reservations_en_cours.none?
  end

  # Remplit la grille rangée par rangée, en sautant la place du chauffeur.
  # `aisle_after` vaut nil : sans couloir, les colonnes extrêmes donnent sur
  # une fenêtre et les colonnes centrales sont au milieu de la banquette.
  def self.sequential_seats(rows:, columns:, count:, driver: { row: 0, col: 0 })
    seats = []
    numero = 0

    rows.times do |row|
      columns.times do |col|
        next if row == driver[:row] && col == driver[:col]
        next if numero >= count

        numero += 1
        cote = (col.zero? || col == columns - 1) ? "Fenêtre" : "Milieu"
        seats << { number: numero.to_s, row: row, col: col, label: "Place #{numero} (#{cote})" }
      end
    end

    seats
  end

  private

  def set_default_seat_layout
    if seat_layout.blank? || seat_layout == {}
      self.seat_layout = Vehicle.default_layout_for(vehicle_type)
      self.total_seats = seat_layout["seats"]&.length || total_seats
    end
  end

  # Le plan de cabine fait foi : annoncer 50 places avec un plan de 19
  # laisserait afficher des places qu'on ne peut pas vendre, et fausserait le
  # décompte des places disponibles.
  def aligner_total_seats
    return if seat_layout.blank? || !seat_layout.is_a?(Hash)

    # Les places hors service figurent sur le plan mais ne se vendent pas.
    self.total_seats = places_vendables.size if seat_layout["seats"].present?
  end
end
