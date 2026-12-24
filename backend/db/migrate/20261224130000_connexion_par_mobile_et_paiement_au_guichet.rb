class ConnexionParMobileEtPaiementAuGuichet < ActiveRecord::Migration[8.1]
  class Compte < ActiveRecord::Base
    self.table_name = "users"
  end

  class Billet < ActiveRecord::Base
    self.table_name = "reservations"
  end

  class Envoi < ActiveRecord::Base
    self.table_name = "parcels"
  end

  def up
    Compte.find_each do |compte|
      numero = PhoneNumber.normalize(compte.phone_number)
      raise "Compte #{compte.id} : numéro de mobile invalide, à corriger avant de migrer" if numero.nil?

      compte.update_columns(phone_number: numero)
    end
    Billet.find_each { |b| b.update_columns(passenger_phone: PhoneNumber.tidy(b.passenger_phone)) }
    Envoi.find_each do |e|
      e.update_columns(sender_phone: PhoneNumber.tidy(e.sender_phone), receiver_phone: PhoneNumber.tidy(e.receiver_phone))
    end

    remove_index :users, :phone_number
    add_index :users, :phone_number, unique: true
    remove_column :users, :email

    # Plus d'acompte : un billet est impayé ou payé. Les billets dont l'acompte
    # avait été encaissé gardent leur état, et leur solde reste dû.
    Billet.where(payment_status: "pending_deposit").update_all(payment_status: "unpaid")
    change_column_default :reservations, :payment_status, from: "pending_deposit", to: "unpaid"
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "Les adresses e-mail ont été supprimées"
  end
end
