# frozen_string_literal: true

class CreateTrainingTables < ActiveRecord::Migration[8.1]
  def change
    create_table :exercises do |t|
      t.string :slug, null: false, index: { unique: true }
      t.string :name, null: false
      t.string :alias, :equip, :how
      t.boolean :main, :uses_rm, null: false, default: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    create_table :marks do |t|
      t.references :exercise, null: false, foreign_key: true
      t.string :uid, index: { unique: true }
      t.string :kind, null: false
      t.integer :reps, :sets
      t.decimal :kg, precision: 6, scale: 2
      t.date :date
      t.string :note
      t.timestamps
    end
    create_table :workouts do |t|
      t.string :uid, index: { unique: true }
      t.date :date, null: false, index: true
      t.integer :week
      t.references :main_exercise, foreign_key: { to_table: :exercises }
      t.string :status, null: false, default: "planned"
      t.text :notes
      t.timestamps
    end
    create_table :workout_items do |t|
      t.references :workout, null: false, foreign_key: true
      t.references :exercise, null: false, foreign_key: true
      t.integer :position, null: false
      t.string :block, :reps, :notes
      t.integer :sets
      t.decimal :pct, precision: 5, scale: 2
      t.decimal :target, precision: 6, scale: 2
      t.timestamps
    end
    create_table :workout_sets do |t|
      t.references :workout_item, null: false, foreign_key: true
      t.integer :position, null: false
      t.integer :reps
      t.decimal :kg, precision: 6, scale: 2
      t.timestamps
    end
  end
end
