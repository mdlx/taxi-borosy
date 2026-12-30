# Codes à usage unique de la connexion du chef de gare : seule l'empreinte
# du code est gardée, jamais le code lui-même.
class CreateOtpCodes < ActiveRecord::Migration[8.1]
  def change
    create_table :otp_codes do |t|
      t.references :user, null: false, foreign_key: true
      t.string :purpose, null: false, default: "login"
      t.string :code_digest, null: false
      t.integer :attempts, null: false, default: 0
      t.datetime :expires_at, null: false
      t.datetime :consumed_at
      t.timestamps
    end

    add_index :otp_codes, [ :user_id, :purpose, :created_at ]
  end
end
