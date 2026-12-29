# frozen_string_literal: true

class UseMainLiftOneRepMaxAsIs < ActiveRecord::Migration[8.1]
  def change
    remove_column :exercises, :main_percentage, :decimal, precision: 5, scale: 2
  end
end
