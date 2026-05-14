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

ActiveRecord::Schema[8.1].define(version: 2026_05_14_004453) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "households", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "invite_token"
    t.datetime "invite_token_expires_at"
    t.string "name", null: false
    t.jsonb "reminder_thresholds", default: [30, 7, 1]
    t.datetime "updated_at", null: false
    t.index ["invite_token"], name: "index_households_on_invite_token", unique: true
  end

  create_table "items", force: :cascade do |t|
    t.string "category"
    t.datetime "created_at", null: false
    t.bigint "household_id", null: false
    t.boolean "is_archived", default: false, null: false
    t.string "manufacturer"
    t.string "name", null: false
    t.text "notes"
    t.decimal "price", precision: 10, scale: 2
    t.date "purchase_date", null: false
    t.string "serial_number"
    t.string "store"
    t.datetime "updated_at", null: false
    t.integer "warranty_duration_months"
    t.date "warranty_expires_on"
    t.index ["category"], name: "index_items_on_category"
    t.index ["household_id", "name"], name: "index_items_on_household_id_and_name"
    t.index ["household_id"], name: "index_items_on_household_id"
    t.index ["is_archived"], name: "index_items_on_is_archived"
    t.index ["warranty_expires_on"], name: "index_items_on_warranty_expires_on"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.bigint "household_id", null: false
    t.integer "invited_by_user_id"
    t.string "name", null: false
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["household_id"], name: "index_users_on_household_id"
    t.index ["invited_by_user_id"], name: "index_users_on_invited_by_user_id"
  end

  create_table "warranty_notifications", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "days_before_expiry", null: false
    t.bigint "item_id", null: false
    t.datetime "sent_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["item_id", "user_id", "days_before_expiry"], name: "index_warranty_notifications_uniqueness", unique: true
    t.index ["item_id"], name: "index_warranty_notifications_on_item_id"
    t.index ["user_id"], name: "index_warranty_notifications_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "items", "households"
  add_foreign_key "sessions", "users"
  add_foreign_key "users", "households"
  add_foreign_key "warranty_notifications", "items"
  add_foreign_key "warranty_notifications", "users"
end
