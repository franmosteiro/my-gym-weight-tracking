# frozen_string_literal: true

class WorkoutItem < ApplicationRecord
  belongs_to :workout
  belongs_to :exercise
  has_many :done_sets, -> { order(:position) }, class_name: "WorkoutSet", inverse_of: :workout_item, dependent: :destroy

  validates :sets, numericality: { only_integer: true, in: 1..50 }, allow_nil: true
  validates :pct, numericality: { greater_than: 0, less_than_or_equal_to: 150 }, allow_nil: true
  validates :target, numericality: { greater_than: 0, less_than: 1000 }, allow_nil: true
end
