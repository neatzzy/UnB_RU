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

ActiveRecord::Schema[8.1].define(version: 2026_11_30_120000) do
  create_table "accesses", force: :cascade do |t|
    t.string "student_id"
    t.string "registration", null: false
    t.integer "restaurant_id", null: false
    t.integer "turnstile_id", null: false
    t.string "status", null: false
    t.string "reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "shift_id"
    t.index ["restaurant_id"], name: "index_accesses_on_restaurant_id"
    t.index ["shift_id"], name: "index_accesses_on_shift_id"
    t.index ["student_id"], name: "index_accesses_on_student_id"
    t.index ["turnstile_id"], name: "index_accesses_on_turnstile_id"
  end

  create_table "accounts", primary_key: "user", id: :string, force: :cascade do |t|
    t.string "name"
    t.string "password_digest"
    t.string "role"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "fast_pass_enrollments", force: :cascade do |t|
    t.string "student_id", null: false
    t.integer "timeframe_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "status", default: "enrolled", null: false
    t.integer "restaurant_id"
    t.date "date"
    t.string "qr_code"
    t.index ["qr_code"], name: "index_fast_pass_enrollments_on_qr_code", unique: true
    t.index ["restaurant_id"], name: "index_fast_pass_enrollments_on_restaurant_id"
    t.index ["student_id", "timeframe_id"], name: "index_fast_pass_enrollments_on_student_id_and_timeframe_id", unique: true
    t.index ["timeframe_id"], name: "index_fast_pass_enrollments_on_timeframe_id"
  end

  create_table "fast_pass_settings", force: :cascade do |t|
    t.integer "delay_tolerance_minutes", default: 0, null: false
    t.integer "early_release_minutes", default: 0, null: false
    t.boolean "delay_tolerance_enabled", default: true, null: false
    t.boolean "singleton", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "default_quota", default: 30, null: false
    t.index ["singleton"], name: "index_fast_pass_settings_on_singleton", unique: true
  end

  create_table "notifications", force: :cascade do |t|
    t.integer "fast_pass_enrollment_id", null: false
    t.string "message", null: false
    t.datetime "sent_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fast_pass_enrollment_id"], name: "index_notifications_on_fast_pass_enrollment_id"
  end

  create_table "restaurants", force: :cascade do |t|
    t.string "name"
    t.string "campus"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name", "campus"], name: "index_restaurants_on_name_and_campus", unique: true
  end

  create_table "shifts", force: :cascade do |t|
    t.string "meal_type", null: false
    t.time "starts_at", null: false
    t.time "ends_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["meal_type"], name: "index_shifts_on_meal_type", unique: true
  end

  create_table "students", primary_key: "user", id: :string, force: :cascade do |t|
    t.integer "balance_cents", default: 0, null: false
    t.datetime "blocked_until"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "timeframes", force: :cascade do |t|
    t.integer "shift_id", null: false
    t.time "starts_at", null: false
    t.time "ends_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "quota"
    t.index ["shift_id"], name: "index_timeframes_on_shift_id"
  end

  create_table "transactions", force: :cascade do |t|
    t.string "student_id", null: false
    t.integer "access_id"
    t.string "kind", null: false
    t.string "payment_method"
    t.integer "amount_cents", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["access_id"], name: "index_transactions_on_access_id"
    t.index ["student_id"], name: "index_transactions_on_student_id"
  end

  create_table "turnstiles", force: :cascade do |t|
    t.string "name"
    t.string "operation"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "restaurant_id", null: false
    t.string "operator_id"
    t.integer "capacity"
    t.boolean "fastpass_corridor", default: false, null: false
    t.index ["name", "restaurant_id"], name: "index_turnstiles_on_name_and_restaurant_id", unique: true
    t.index ["operator_id"], name: "index_turnstiles_on_operator_id"
    t.index ["restaurant_id"], name: "index_turnstiles_on_restaurant_id"
  end

  add_foreign_key "accesses", "restaurants"
  add_foreign_key "accesses", "shifts"
  add_foreign_key "accesses", "students", primary_key: "user"
  add_foreign_key "accesses", "turnstiles"
  add_foreign_key "fast_pass_enrollments", "restaurants"
  add_foreign_key "fast_pass_enrollments", "students", primary_key: "user"
  add_foreign_key "fast_pass_enrollments", "timeframes", on_delete: :restrict
  add_foreign_key "notifications", "fast_pass_enrollments"
  add_foreign_key "students", "accounts", column: "user", primary_key: "user"
  add_foreign_key "timeframes", "shifts"
  add_foreign_key "transactions", "accesses"
  add_foreign_key "transactions", "students", primary_key: "user"
  add_foreign_key "turnstiles", "accounts", column: "operator_id", primary_key: "user"
  add_foreign_key "turnstiles", "restaurants"
end
