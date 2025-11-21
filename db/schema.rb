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

ActiveRecord::Schema[8.0].define(version: 2025_11_19_143000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "agencies", force: :cascade do |t|
    t.string "name"
    t.string "cnpj"
    t.text "address"
    t.string "phone"
    t.string "email"
    t.string "logo"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "theme_mode", default: "light", null: false
    t.string "foreground_color", default: "#1f2937", null: false
    t.string "background_color", default: "#ffffff", null: false
    t.string "color", default: "#008060", null: false
    t.index ["theme_mode"], name: "index_agencies_on_theme_mode"
  end

  create_table "airlines", force: :cascade do |t|
    t.string "name"
    t.string "company"
    t.string "logo"
    t.string "codigo_iata"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "airports", force: :cascade do |t|
    t.string "code"
    t.string "name"
    t.string "city"
    t.string "country"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "alerts", force: :cascade do |t|
    t.string "alert_type"
    t.datetime "scheduled_time"
    t.datetime "sent_at"
    t.string "status"
    t.string "delivery_method"
    t.text "message_content"
    t.bigint "booking_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "booking_paxes", force: :cascade do |t|
    t.bigint "agency_id"
    t.bigint "booking_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "pax_id"
  end

  create_table "bookings", force: :cascade do |t|
    t.string "pnr"
    t.datetime "booking_date"
    t.string "status"
    t.string "airline"
    t.integer "total_passengers"
    t.text "notes"
    t.bigint "agency_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "origin_airport_id"
    t.bigint "destination_airport_id"
    t.datetime "boarding_time"
    t.boolean "direct_flight", default: true, null: false
    t.datetime "origin_time"
    t.datetime "destination_time"
    t.integer "duration_minutes"
    t.string "baggage_options", default: [], array: true
    t.string "trip_type", default: "one_way", null: false
    t.bigint "pax_id"
    t.string "origin_city"
    t.string "destination_city"
    t.index ["destination_airport_id"], name: "index_bookings_on_destination_airport_id"
    t.index ["destination_city"], name: "index_bookings_on_destination_city"
    t.index ["origin_airport_id"], name: "index_bookings_on_origin_airport_id"
    t.index ["origin_city"], name: "index_bookings_on_origin_city"
    t.index ["trip_type"], name: "index_bookings_on_trip_type"
  end

  create_table "documents", force: :cascade do |t|
    t.string "file_url"
    t.string "document_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "pax_id"
  end

  create_table "flights", force: :cascade do |t|
    t.string "flight_number"
    t.string "origin"
    t.string "destination"
    t.datetime "departure_time"
    t.datetime "arrival_time"
    t.string "airline"
    t.string "seat_number"
    t.string "baggage_allowance"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "booking_id"
  end

  create_table "paxes", force: :cascade do |t|
    t.string "name"
    t.string "cpf"
    t.string "email"
    t.string "phone"
    t.string "notification_pref"
    t.bigint "agency_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["agency_id", "cpf"], name: "index_paxes_on_agency_id_and_cpf_unique", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "name"
    t.string "role"
    t.bigint "agency_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "bookings", "airports", column: "destination_airport_id"
  add_foreign_key "bookings", "airports", column: "origin_airport_id"
end
