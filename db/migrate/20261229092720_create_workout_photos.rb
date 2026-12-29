# frozen_string_literal: true

class CreateWorkoutPhotos < ActiveRecord::Migration[8.1]
  def change
    create_table :workout_photos do |t|
      t.references :workout, null: false, foreign_key: true, index: { unique: true }
      t.binary :data, null: false
      t.timestamps
    end
  end
end
