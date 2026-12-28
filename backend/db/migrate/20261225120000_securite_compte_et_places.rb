# Sécurité : un jeton se révoque (token_version) et une place ne se vend
# jamais deux fois — la seconde ligne ne repose plus seulement sur le verrou
# applicatif du contrôleur.
class SecuriteCompteEtPlaces < ActiveRecord::Migration[8.1]
  def up
    unless column_exists?(:users, :token_version)
      add_column :users, :token_version, :integer, default: 0, null: false
    end

    # Avant de poser l'index unique, on vérifie qu'aucune place n'est déjà
    # vendue deux fois : un index qui échouerait en production bloquerait le
    # démarrage sans dire pourquoi.
    doublons = ActiveRecord::Base.connection.select_all(<<~SQL.squish).rows
      SELECT trip_id, seat_number, COUNT(*) AS fois
      FROM reservations
      WHERE status <> 'cancelled'
      GROUP BY trip_id, seat_number
      HAVING COUNT(*) > 1
    SQL

    if doublons.any?
      liste = doublons.map { |trip_id, place, fois| "#{place} (voyage #{trip_id}, #{fois} fois)" }.join(", ")
      raise ActiveRecord::MigrationError,
            "Places vendues plusieurs fois : #{liste}. Annulez ces doublons avant de migrer."
    end

    add_index :reservations, [ :trip_id, :seat_number ],
              unique: true,
              where: "status <> 'cancelled'",
              name: "index_reservations_on_trip_et_place"
  end

  def down
    remove_index :reservations, name: "index_reservations_on_trip_et_place" if index_exists?(:reservations, [ :trip_id, :seat_number ], name: "index_reservations_on_trip_et_place")
    remove_column :users, :token_version if column_exists?(:users, :token_version)
  end
end
