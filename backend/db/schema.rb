# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_30_090000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "otp_codes", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "purpose", default: "login", null: false
    t.string "code_digest", null: false
    t.integer "attempts", default: 0, null: false
    t.datetime "expires_at", null: false
    t.datetime "consumed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "purpose", "created_at"], name: "index_otp_codes_on_user_id_and_purpose_and_created_at"
    t.index ["user_id"], name: "index_otp_codes_on_user_id"
  end

  create_table "parcels", force: :cascade do |t|
    t.bigint "trip_id"
    t.bigint "registered_by_id", null: false
    t.string "tracking_number", null: false
    t.string "sender_name", null: false
    t.string "sender_phone", null: false
    t.string "receiver_name", null: false
    t.string "receiver_phone", null: false
    t.string "receiver_cin"
    t.string "origin_city", null: false
    t.string "destination_city", null: false
    t.text "description"
    t.decimal "weight_kg", precision: 8, scale: 2, default: "1.0"
    t.decimal "price", precision: 10, scale: 2, null: false
    t.string "status", default: "registered", null: false
    t.boolean "is_paid", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["registered_by_id"], name: "index_parcels_on_registered_by_id"
    t.index ["status"], name: "index_parcels_on_status"
    t.index ["tracking_number"], name: "index_parcels_on_tracking_number", unique: true
    t.index ["trip_id"], name: "index_parcels_on_trip_id"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "reservation_id", null: false
    t.bigint "collected_by_id"
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.string "payment_type", null: false
    t.string "payment_method", null: false
    t.string "transaction_ref"
    t.string "status", default: "completed", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["collected_by_id"], name: "index_payments_on_collected_by_id"
    t.index ["reservation_id"], name: "index_payments_on_reservation_id"
    t.index ["transaction_ref"], name: "index_payments_on_transaction_ref"
  end

  create_table "reservations", force: :cascade do |t|
    t.bigint "trip_id", null: false
    t.bigint "user_id"
    t.string "seat_number", null: false
    t.string "passenger_name", null: false
    t.string "passenger_phone", null: false
    t.string "passenger_cin"
    t.string "booking_code", null: false
    t.decimal "total_amount", precision: 10, scale: 2, null: false
    t.decimal "deposit_amount", precision: 10, scale: 2, null: false
    t.decimal "remaining_amount", precision: 10, scale: 2, null: false
    t.string "status", default: "pending", null: false
    t.string "payment_status", default: "unpaid", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["booking_code"], name: "index_reservations_on_booking_code", unique: true
    t.index ["trip_id", "seat_number", "status"], name: "index_reservations_on_trip_id_and_seat_number_and_status"
    t.index ["trip_id", "seat_number"], name: "index_reservations_on_trip_et_place", unique: true, where: "((status)::text <> 'cancelled'::text)"
    t.index ["trip_id"], name: "index_reservations_on_trip_id"
    t.index ["user_id"], name: "index_reservations_on_user_id"
  end

  create_table "trips", force: :cascade do |t|
    t.bigint "vehicle_id", null: false
    t.bigint "created_by_id", null: false
    t.string "departure_city", null: false
    t.string "arrival_city", null: false
    t.datetime "departure_time", null: false
    t.datetime "estimated_arrival_time"
    t.decimal "price_per_seat", precision: 10, scale: 2, null: false
    t.string "status", default: "scheduled", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_by_id"], name: "index_trips_on_created_by_id"
    t.index ["departure_city", "arrival_city", "departure_time"], name: "idx_on_departure_city_arrival_city_departure_time_b39c51df3c"
    t.index ["status"], name: "index_trips_on_status"
    t.index ["vehicle_id"], name: "index_trips_on_vehicle_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "password_digest", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "phone_number", null: false
    t.string "role", default: "passenger", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "token_version", default: 0, null: false
    t.index ["phone_number"], name: "index_users_on_phone_number", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  create_table "vehicles", force: :cascade do |t|
    t.bigint "owner_id", null: false
    t.string "registration_number", null: false
    t.string "brand", null: false
    t.string "model", null: false
    t.string "vehicle_type", default: "sprinter_19", null: false
    t.integer "total_seats", default: 19, null: false
    t.jsonb "seat_layout", default: {}
    t.string "status", default: "active", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["owner_id"], name: "index_vehicles_on_owner_id"
    t.index ["registration_number"], name: "index_vehicles_on_registration_number", unique: true
    t.index ["status"], name: "index_vehicles_on_status"
  end

  add_foreign_key "otp_codes", "users"
  add_foreign_key "parcels", "trips"
  add_foreign_key "parcels", "users", column: "registered_by_id"
  add_foreign_key "payments", "reservations"
  add_foreign_key "payments", "users", column: "collected_by_id"
  add_foreign_key "reservations", "trips"
  add_foreign_key "reservations", "users"
  add_foreign_key "trips", "users", column: "created_by_id"
  add_foreign_key "trips", "vehicles"
  add_foreign_key "vehicles", "users", column: "owner_id"
end
