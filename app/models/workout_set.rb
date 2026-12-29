# frozen_string_literal: true

class WorkoutSet < ApplicationRecord
  belongs_to :workout_item

  validates :reps, numericality: { only_integer: true, in: 1..1000 }, allow_nil: true
  validates :kg, numericality: { greater_than: 0, less_than: 1000 }, allow_nil: true

  def one_rep_max
    OneRepMaxCalculator.call(kg:, reps:)
  end
end
