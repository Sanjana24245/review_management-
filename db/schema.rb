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

ActiveRecord::Schema[7.2].define(version: 2026_12_18_063721) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "businesses", force: :cascade do |t|
    t.string "name", null: false
    t.string "city", null: false
    t.string "phone", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["city"], name: "index_businesses_on_city"
    t.index ["name"], name: "index_businesses_on_name"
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
    t.index ["business_id", "created_at"], name: "index_feedbacks_on_business_id_and_created_at"
    t.index ["business_id"], name: "index_feedbacks_on_business_id"
    t.index ["customer_email"], name: "index_feedbacks_on_customer_email"
    t.index ["status"], name: "index_feedbacks_on_status"
    t.check_constraint "rating >= 1 AND rating <= 5", name: "feedbacks_rating_between_1_and_5"
    t.check_constraint "status::text = ANY (ARRAY['new'::character varying, 'replied'::character varying, 'closed'::character varying]::text[])", name: "feedbacks_status_is_valid"
  end

  add_foreign_key "feedbacks", "businesses"
end
