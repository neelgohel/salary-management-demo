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

ActiveRecord::Schema[8.1].define(version: 2026_12_08_090608) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "countries", force: :cascade do |t|
    t.string "name", null: false
    t.string "currency", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_countries_on_name", unique: true
  end

  create_table "departments", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_departments_on_name", unique: true
  end

  create_table "designations", force: :cascade do |t|
    t.string "title", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "department_id", null: false
    t.index ["department_id"], name: "index_designations_on_department_id"
    t.index ["title"], name: "index_designations_on_title", unique: true
  end

  create_table "devise_invitations", force: :cascade do |t|
    t.string "invitation_token"
    t.datetime "invitation_created_at"
    t.datetime "invitation_sent_at"
    t.datetime "invitation_accepted_at"
    t.datetime "superseded_at"
    t.string "superseded_reason"
    t.datetime "revoked_at"
    t.datetime "resource_created_at"
    t.json "invite_key", default: {}, null: false
    t.string "invite_key_digest", null: false
    t.string "invitable_type"
    t.bigint "invitable_id"
    t.string "invited_by_type"
    t.bigint "invited_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invitable_type", "invitable_id"], name: "index_devise_invitations_on_invitable"
    t.index ["invitable_type", "invite_key_digest"], name: "index_devise_invitations_on_type_and_invite_key"
    t.index ["invitation_token"], name: "index_devise_invitations_on_invitation_token", unique: true
    t.index ["invited_by_type", "invited_by_id"], name: "index_devise_invitations_on_invited_by"
  end

  create_table "employee_designations", force: :cascade do |t|
    t.bigint "employee_id", null: false
    t.bigint "designation_id", null: false
    t.float "ctc", null: false
    t.boolean "is_current", default: false, null: false
    t.date "from_date"
    t.date "to_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["designation_id"], name: "index_employee_designations_on_designation_id"
    t.index ["employee_id", "designation_id", "from_date", "to_date"], name: "idx_on_employee_id_designation_id_from_date_to_date_a4a7f17060", unique: true
    t.index ["employee_id"], name: "index_employee_designations_on_employee_id"
  end

  create_table "employees", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "failed_attempts", default: 0, null: false
    t.string "unlock_token"
    t.datetime "locked_at"
    t.string "employee_code", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "personal_email", null: false
    t.bigint "country_id"
    t.date "date_of_joining", null: false
    t.date "date_of_exit"
    t.integer "status", null: false
    t.bigint "mobile", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "is_full_admin", default: false
    t.index ["country_id"], name: "index_employees_on_country_id"
    t.index ["email"], name: "index_employees_on_email", unique: true
    t.index ["employee_code"], name: "index_employees_on_employee_code", unique: true
    t.index ["mobile"], name: "index_employees_on_mobile", unique: true
    t.index ["personal_email"], name: "index_employees_on_personal_email", unique: true
    t.index ["reset_password_token"], name: "index_employees_on_reset_password_token", unique: true
    t.index ["unlock_token"], name: "index_employees_on_unlock_token", unique: true
  end

  create_table "jwt_denylist", force: :cascade do |t|
    t.string "jti", null: false
    t.datetime "exp", null: false
    t.index ["jti"], name: "index_jwt_denylist_on_jti", unique: true
  end

  create_table "pay_components", force: :cascade do |t|
    t.string "name", null: false
    t.string "calculation_type", null: false
    t.float "value", null: false
    t.bigint "country_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["country_id"], name: "index_pay_components_on_country_id"
  end

  create_table "pay_deductions", force: :cascade do |t|
    t.string "name", null: false
    t.string "calculation_type", null: false
    t.float "value", null: false
    t.bigint "country_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["country_id"], name: "index_pay_deductions_on_country_id"
  end

  create_table "payslip_line_items", force: :cascade do |t|
    t.bigint "payslip_id", null: false
    t.float "amount", null: false
    t.string "line_item_type", null: false
    t.bigint "line_item_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["line_item_type", "line_item_id"], name: "index_payslip_line_items_on_line_item"
    t.index ["payslip_id"], name: "index_payslip_line_items_on_payslip_id"
  end

  create_table "payslips", force: :cascade do |t|
    t.bigint "employee_id", null: false
    t.date "from_date", null: false
    t.date "to_date", null: false
    t.float "lop_days", default: 0.0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id"], name: "index_payslips_on_employee_id"
  end

  add_foreign_key "designations", "departments"
  add_foreign_key "employee_designations", "designations"
  add_foreign_key "employee_designations", "employees"
  add_foreign_key "pay_components", "countries"
  add_foreign_key "pay_deductions", "countries"
  add_foreign_key "payslip_line_items", "payslips"
  add_foreign_key "payslips", "employees"
end
