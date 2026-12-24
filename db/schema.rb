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

ActiveRecord::Schema[8.0].define(version: 2026_12_24_113748) do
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

  create_table "businesses", force: :cascade do |t|
    t.string "name", null: false
    t.string "city", null: false
    t.string "phone", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.text "address", null: false
    t.index ["city"], name: "index_businesses_on_city"
    t.index ["name"], name: "index_businesses_on_name"
    t.index ["user_id"], name: "index_businesses_on_user_id"
  end

  create_table "feedbacks", force: :cascade do |t|
    t.bigint "business_id", null: false
    t.string "customer_name", null: false
    t.string "customer_email", null: false
    t.boolean "marketing_consent", default: false, null: false
    t.integer "rating", null: false
    t.text "comment", null: false
    t.string "status", default: "new", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "mailchimp_sync_status", default: "skipped", null: false
    t.string "mailchimp_sync_error"
    t.datetime "mailchimp_synced_at"
    t.string "source", default: "public_form", null: false
    t.datetime "owner_alert_sent_at"
    t.index ["business_id", "created_at"], name: "index_feedbacks_on_business_id_and_created_at"
    t.index ["business_id"], name: "index_feedbacks_on_business_id"
    t.index ["customer_email"], name: "index_feedbacks_on_customer_email"
    t.index ["mailchimp_sync_status"], name: "index_feedbacks_on_mailchimp_sync_status"
    t.index ["status"], name: "index_feedbacks_on_status"
    t.check_constraint "rating >= 1 AND rating <= 5", name: "feedbacks_rating_between_1_and_5"
    t.check_constraint "status::text = ANY (ARRAY['new'::character varying::text, 'replied'::character varying::text, 'closed'::character varying::text])", name: "feedbacks_status_is_valid"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "businesses", "users"
  add_foreign_key "feedbacks", "businesses"
end
