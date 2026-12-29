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

ActiveRecord::Schema[8.1].define(version: 2026_12_29_092720) do
  create_table "exercises", force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.string "alias"
    t.string "equip"
    t.string "how"
    t.boolean "main", default: false, null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "main_exercise_id"
    t.decimal "main_percentage", precision: 5, scale: 2, default: "100.0", null: false
    t.index ["main_exercise_id"], name: "index_exercises_on_main_exercise_id"
    t.index ["slug"], name: "index_exercises_on_slug", unique: true
  end

  create_table "marks", force: :cascade do |t|
    t.integer "exercise_id", null: false
    t.string "uid"
    t.string "kind", null: false
    t.integer "reps"
    t.integer "sets"
    t.decimal "kg", precision: 6, scale: 2
    t.date "date"
    t.string "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["exercise_id"], name: "index_marks_on_exercise_id"
    t.index ["uid"], name: "index_marks_on_uid", unique: true
  end

  create_table "workout_items", force: :cascade do |t|
    t.integer "workout_id", null: false
    t.integer "exercise_id", null: false
    t.integer "position", null: false
    t.string "block"
    t.string "reps"
    t.string "notes"
    t.integer "sets"
    t.decimal "pct", precision: 5, scale: 2
    t.decimal "target", precision: 6, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["exercise_id"], name: "index_workout_items_on_exercise_id"
    t.index ["workout_id"], name: "index_workout_items_on_workout_id"
  end

  create_table "workout_photos", force: :cascade do |t|
    t.integer "workout_id", null: false
    t.binary "data", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["workout_id"], name: "index_workout_photos_on_workout_id", unique: true
  end

  create_table "workout_sets", force: :cascade do |t|
    t.integer "workout_item_id", null: false
    t.integer "position", null: false
    t.integer "reps"
    t.decimal "kg", precision: 6, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["workout_item_id"], name: "index_workout_sets_on_workout_item_id"
  end

  create_table "workouts", force: :cascade do |t|
    t.date "date", null: false
    t.integer "week"
    t.integer "main_exercise_id"
    t.string "status", default: "planned", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["date"], name: "index_workouts_on_date"
    t.index ["main_exercise_id"], name: "index_workouts_on_main_exercise_id"
  end

  add_foreign_key "exercises", "exercises", column: "main_exercise_id"
  add_foreign_key "marks", "exercises"
  add_foreign_key "workout_items", "exercises"
  add_foreign_key "workout_items", "workouts"
  add_foreign_key "workout_photos", "workouts"
  add_foreign_key "workout_sets", "workout_items"
  add_foreign_key "workouts", "exercises", column: "main_exercise_id"
end
