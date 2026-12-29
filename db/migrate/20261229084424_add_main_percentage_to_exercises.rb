# frozen_string_literal: true

class AddMainPercentageToExercises < ActiveRecord::Migration[8.1]
  PERCENTAGES = {
    "sentadilla-frontal" => 70,
    "hip-thrust" => 103,
    "press-militar" => 60,
    "row-overhead" => 50,
    "bent-over-row" => 90,
    "lunges-barra" => 50,
    "back-squat-lunges" => 50,
  }.freeze

  def up
    add_column :exercises, :main_percentage, :decimal, precision: 5, scale: 2, null: false, default: 100
    PERCENTAGES.each do |slug, percentage|
      execute("UPDATE exercises SET main_percentage = #{percentage} WHERE slug = #{quote(slug)}")
    end
  end

  def down
    remove_column :exercises, :main_percentage
  end
end
