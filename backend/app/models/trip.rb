class Trip < ApplicationRecord
  belongs_to :vehicle
  belongs_to :created_by, class_name: "User"
  has_many :reservations, dependent: :destroy
  has_many :parcels, dependent: :nullify

  STATUSES = %w[scheduled boarding in_transit completed cancelled].freeze

  # Faute d'heure d'arrivée saisie, on suppose qu'un véhicule reste engagé
  # six heures : c'est l'ordre de grandeur d'une liaison nationale, et ça
  # suffit à repérer deux départs programmés le même matin.
  DUREE_PAR_DEFAUT = 6.hours
  # Au-delà, c'est une faute de frappe sur la date, pas un long trajet.
  DUREE_MAXIMALE = 48.hours

  before_validation :normaliser_les_villes

  validates :departure_city, :arrival_city, :departure_time, :price_per_seat, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :price_per_seat, numericality: { greater_than: 0 }

  # Sens unique : un départ ne repasse pas à l'état précédent et, surtout, ne
  # rouvre pas aux ventes une fois terminé ou annulé.
  TRANSITIONS = {
    "scheduled"  => %w[boarding in_transit cancelled],
    "boarding"   => %w[in_transit completed cancelled],
    "in_transit" => %w[completed cancelled],
    "completed"  => %w[],
    "cancelled"  => %w[]
  }.freeze

  # Un départ passé ne se programme pas — mais un départ déjà parti se modifie
  # encore, pour l'embarquer puis le clore.
  validate :depart_dans_le_futur, on: :create
  validate :arrivee_apres_depart
  validate :duree_vraisemblable
  validate :villes_distinctes
  validate :vehicule_en_service, if: :horaire_ou_vehicule_touche?
  validate :vehicule_libre, if: :horaire_ou_vehicule_touche?
  validate :transition_de_statut, on: :update

  scope :active_departures, -> { where.not(status: "cancelled").order(departure_time: :asc) }

  # On vend jusqu'à l'heure prévue, ou au-delà tant que l'embarquement dure :
  # un taxi-brousse part souvent en retard. Un départ parti, clos ou annulé ne
  # se réserve plus.
  def reservable?
    status == "boarding" || (status == "scheduled" && departure_time.present? && departure_time.future?)
  end

  # Un départ engagé ou terminé : le voyageur ne peut plus annuler son billet
  # de lui-même — c'est le guichet qui libère la place d'un absent. Un départ
  # annulé, lui, rend la main au passager.
  def parti?
    return false if status == "cancelled"
    return true if %w[in_transit completed].include?(status)

    departure_time.present? && departure_time < Time.current
  end

  def active_reservations
    reservations.where(status: %w[pending confirmed boarded])
  end

  def available_seats_count
    total = vehicle&.total_seats || 0
    reserved = active_reservations.count
    [ total - reserved, 0 ].max
  end

  # Fin d'engagement du véhicule, heure d'arrivée saisie ou durée supposée.
  def fin_prevue
    return nil if departure_time.blank?

    estimated_arrival_time || departure_time + DUREE_PAR_DEFAUT
  end

  # Consultable sans connexion : l'état des places, jamais l'identité ni le
  # téléphone de ceux qui les occupent. Le guichet passe par le manifeste.
  def seat_status_map
    res_map = {}
    active_reservations.each do |res|
      res_map[res.seat_number] = {
        seat_number: res.seat_number,
        status: res.status # pending, confirmed, boarded
      }
    end
    res_map
  end

  private

  def transition_de_statut
    return unless will_save_change_to_status?

    depart = status_was
    return if TRANSITIONS.fetch(depart, []).include?(status)

    errors.add(:status, "ne peut pas passer de #{depart} à #{status}")
  end

  def normaliser_les_villes
    self.departure_city = departure_city.to_s.strip.squeeze(" ").presence
    self.arrival_city = arrival_city.to_s.strip.squeeze(" ").presence
  end

  def horaire_ou_vehicule_touche?
    new_record? || vehicle_id_changed? || departure_time_changed? || estimated_arrival_time_changed?
  end

  def depart_dans_le_futur
    return if departure_time.blank?

    errors.add(:base, "La date de départ est déjà passée") if departure_time < Time.current
  end

  def arrivee_apres_depart
    return if departure_time.blank? || estimated_arrival_time.blank?

    if estimated_arrival_time <= departure_time
      errors.add(:base, "L'heure d'arrivée doit suivre l'heure de départ")
    end
  end

  def duree_vraisemblable
    return if departure_time.blank? || estimated_arrival_time.blank?
    return if estimated_arrival_time <= departure_time + DUREE_MAXIMALE

    errors.add(:base, "Le trajet dépasse #{DUREE_MAXIMALE.in_hours.to_i} h : vérifiez la date d'arrivée")
  end

  def villes_distinctes
    return if departure_city.blank? || arrival_city.blank?

    if departure_city.casecmp?(arrival_city)
      errors.add(:base, "La ville d'arrivée doit différer de la ville de départ")
    end
  end

  def vehicule_en_service
    return if vehicle.blank?
    return if vehicle.status == "active"

    libelle = vehicle.status == "maintenance" ? "en maintenance" : "hors service"
    errors.add(:base, "#{vehicle.brand} #{vehicle.model} est #{libelle}")
  end

  # Un véhicule ne peut pas être sur deux lignes à la fois. La fenêtre de
  # recherche est bornée pour ne pas relire tout l'historique du véhicule.
  def vehicule_libre
    return if vehicle_id.blank? || departure_time.blank?

    marge = DUREE_MAXIMALE
    voisins = Trip.where(vehicle_id: vehicle_id)
                  .where.not(status: %w[cancelled completed])
                  .where(departure_time: (departure_time - marge)..(fin_prevue + marge))
    voisins = voisins.where.not(id: id) if persisted?

    conflit = voisins.find { |autre| chevauche?(autre) }
    return if conflit.nil?

    errors.add(:base, "Ce véhicule est déjà engagé sur #{conflit.departure_city} → " \
                      "#{conflit.arrival_city}, le #{conflit.departure_time.strftime('%d/%m à %H:%M')}")
  end

  def chevauche?(autre)
    return false if autre.departure_time.blank?

    departure_time < autre.fin_prevue && autre.departure_time < fin_prevue
  end
end
