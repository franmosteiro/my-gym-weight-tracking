# frozen_string_literal: true

class Mark < ApplicationRecord
  enum :kind, { rm: "rm", working_set: "working_set" }, validate: true

  belongs_to :exercise

  validates :kg, numericality: { greater_than: 0, less_than: 1000 }, allow_nil: true
  validates :reps, numericality: { only_integer: true, in: 1..100 }, allow_nil: true
  validates :kg, :reps, presence: true, if: :rm?

  def one_rep_max
    OneRepMaxCalculator.call(kg:, reps:)
  end

  def day_number
    date ? date.jd : 0
  end

  def chronological_position
    [day_number, id]
  end
end
