# frozen_string_literal: true

class Exercise < ApplicationRecord
  belongs_to :main_exercise, class_name: "Exercise", optional: true
  has_many :marks, dependent: :restrict_with_error
  has_many :workout_items, dependent: :restrict_with_error

  validates :slug, :name, presence: true, uniqueness: true
  validates :main_exercise_id, absence: true, if: :main?

  scope :main_lifts, -> { where(main: true).order(:position) }
  scope :trained_by_percentage, lambda {
    where(id: Mark.rm.select(:exercise_id)).or(where.not(main_exercise_id: nil)).order(:position)
  }

  def known_as
    [slug, name, self.alias].compact
  end

  def training_maxes
    TrainingMaxesCalculator.call(marks: (main_exercise || self).marks)
  end

  def training_one_rep_max
    training_maxes.first&.one_rep_max
  end

  def own_one_rep_max
    TrainingMaxesCalculator.call(marks:).first&.one_rep_max
  end
end
