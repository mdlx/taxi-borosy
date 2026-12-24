class CreateTaxiBorosyTables < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :phone_number, null: false
      t.string :role, null: false, default: "passenger" # passenger, vehicle_owner, manager

      t.timestamps
    end
    add_index :users, :email, unique: true
    add_index :users, :phone_number
    add_index :users, :role

    create_table :vehicles do |t|
      t.references :owner, null: false, foreign_key: { to_table: :users }
      t.string :registration_number, null: false
      t.string :brand, null: false
      t.string :model, null: false
      t.string :vehicle_type, null: false, default: "sprinter_19"
      t.integer :total_seats, null: false, default: 19
      t.jsonb :seat_layout, default: {}
      t.string :status, null: false, default: "active"
      t.text :notes

      t.timestamps
    end
    add_index :vehicles, :registration_number, unique: true
    add_index :vehicles, :status

    create_table :trips do |t|
      t.references :vehicle, null: false, foreign_key: true
      t.references :created_by, null: false, foreign_key: { to_table: :users }
      t.string :departure_city, null: false
      t.string :arrival_city, null: false
      t.datetime :departure_time, null: false
      t.datetime :estimated_arrival_time
      t.decimal :price_per_seat, precision: 10, scale: 2, null: false
      t.string :status, null: false, default: "scheduled" # scheduled, boarding, in_transit, completed, cancelled
      t.text :notes

      t.timestamps
    end
    add_index :trips, [ :departure_city, :arrival_city, :departure_time ]
    add_index :trips, :status

    create_table :reservations do |t|
      t.references :trip, null: false, foreign_key: true
      t.references :user, null: true, foreign_key: true
      t.string :seat_number, null: false
      t.string :passenger_name, null: false
      t.string :passenger_phone, null: false
      t.string :passenger_cin
      t.string :booking_code, null: false
      t.decimal :total_amount, precision: 10, scale: 2, null: false
      t.decimal :deposit_amount, precision: 10, scale: 2, null: false
      t.decimal :remaining_amount, precision: 10, scale: 2, null: false
      t.string :status, null: false, default: "pending" # pending, confirmed, boarded, cancelled
      t.string :payment_status, null: false, default: "pending_deposit" # pending_deposit, deposit_paid, fully_paid, refunded

      t.timestamps
    end
    add_index :reservations, :booking_code, unique: true
    add_index :reservations, [ :trip_id, :seat_number, :status ]

    create_table :payments do |t|
      t.references :reservation, null: false, foreign_key: true
      t.references :collected_by, null: true, foreign_key: { to_table: :users }
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.string :payment_type, null: false # deposit_30, remaining_70
      t.string :payment_method, null: false # mvola, orange_money, airtel_money, cash, card
      t.string :transaction_ref
      t.string :status, null: false, default: "completed"

      t.timestamps
    end
    add_index :payments, :transaction_ref

    create_table :parcels do |t|
      t.references :trip, null: true, foreign_key: true
      t.references :registered_by, null: false, foreign_key: { to_table: :users }
      t.string :tracking_number, null: false
      t.string :sender_name, null: false
      t.string :sender_phone, null: false
      t.string :receiver_name, null: false
      t.string :receiver_phone, null: false
      t.string :receiver_cin
      t.string :origin_city, null: false
      t.string :destination_city, null: false
      t.text :description
      t.decimal :weight_kg, precision: 8, scale: 2, default: 1.0
      t.decimal :price, precision: 10, scale: 2, null: false
      t.string :status, null: false, default: "registered" # registered, loaded, in_transit, arrived, delivered, cancelled
      t.boolean :is_paid, default: true

      t.timestamps
    end
    add_index :parcels, :tracking_number, unique: true
    add_index :parcels, :status
  end
end
