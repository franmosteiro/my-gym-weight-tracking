# frozen_string_literal: true

class DropUnusedColumns < ActiveRecord::Migration[8.1]
  def change
    remove_index :workouts, :uid, unique: true
    remove_column :workouts, :uid, :string
    remove_column :exercises, :uses_rm, :boolean, null: false, default: false
  end
end
