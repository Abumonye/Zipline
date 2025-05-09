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

ActiveRecord::Schema[7.0].define(version: 2025_05_09_055009) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "clients", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "active", default: true
  end

  create_table "delayed_jobs", force: :cascade do |t|
    t.integer "priority", default: 0, null: false
    t.integer "attempts", default: 0, null: false
    t.text "handler", null: false
    t.text "last_error"
    t.datetime "run_at"
    t.datetime "locked_at"
    t.datetime "failed_at"
    t.string "locked_by"
    t.string "queue"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["priority", "run_at"], name: "delayed_jobs_priority"
  end

  create_table "employee_in_projects", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "ziipline_project_id"
    t.string "assignment_level"
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "updated_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.integer "assignment_hours"
    t.date "end_date"
    t.index ["user_id"], name: "index_employee_in_projects_on_user_id"
    t.index ["ziipline_project_id"], name: "index_employee_in_projects_on_ziipline_project_id"
  end

  create_table "internal_task_in_timesheets", force: :cascade do |t|
    t.bigint "timesheet_id"
    t.bigint "internal_task_id"
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "updated_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.index ["internal_task_id"], name: "index_internal_task_in_timesheets_on_internal_task_id"
    t.index ["timesheet_id"], name: "index_internal_task_in_timesheets_on_timesheet_id"
  end

  create_table "internal_tasks", force: :cascade do |t|
    t.string "task_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "placeholder_in_projects", force: :cascade do |t|
    t.bigint "role_id"
    t.bigint "ziipline_project_id"
    t.integer "assignment_hours"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["role_id"], name: "index_placeholder_in_projects_on_role_id"
    t.index ["ziipline_project_id"], name: "index_placeholder_in_projects_on_ziipline_project_id"
  end

  create_table "project_in_timesheets", force: :cascade do |t|
    t.bigint "timesheet_id"
    t.bigint "ziipline_project_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["timesheet_id"], name: "index_project_in_timesheets_on_timesheet_id"
    t.index ["ziipline_project_id"], name: "index_project_in_timesheets_on_ziipline_project_id"
  end

  create_table "roles", force: :cascade do |t|
    t.string "name"
    t.decimal "hourly_rate", precision: 5, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "sessions", force: :cascade do |t|
    t.string "session_id", null: false
    t.text "data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["session_id"], name: "index_sessions_on_session_id", unique: true
    t.index ["updated_at"], name: "index_sessions_on_updated_at"
  end

  create_table "timesheets", force: :cascade do |t|
    t.date "date"
    t.float "time_spent"
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "updated_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.bigint "user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "first_name"
    t.string "last_name"
    t.integer "available_hours"
    t.string "access", default: "employee"
    t.bigint "roles_id"
    t.boolean "active", default: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["roles_id"], name: "index_users_on_roles_id"
  end

  create_table "ziipline_projects", force: :cascade do |t|
    t.string "project_name"
    t.text "description"
    t.date "start_date"
    t.date "end_date"
    t.string "project_status"
    t.decimal "budget_available"
    t.decimal "budget_used"
    t.integer "manager_id"
    t.integer "client_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "manager_name"
    t.string "client_name"
    t.boolean "active", default: true
  end

  add_foreign_key "users", "roles", column: "roles_id"
end
