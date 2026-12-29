# frozen_string_literal: true

class LinkExercisesToMainLifts < ActiveRecord::Migration[8.1]
  def change
    add_reference :exercises, :main_exercise, foreign_key: { to_table: :exercises }
    add_column :exercises, :main_percentage, :decimal, precision: 5, scale: 2
  end
end
