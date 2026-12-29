# frozen_string_literal: true

class Exercise < ApplicationRecord
  has_many :marks, dependent: :restrict_with_error
  has_many :workout_items, dependent: :restrict_with_error

  validates :slug, :name, presence: true, uniqueness: true

  scope :trained_by_percentage, -> { where(id: Mark.rm.select(:exercise_id)).order(:position) }

  def known_as
    [slug, name, self.alias].compact
  end

  def training_maxes
    TrainingMaxesCalculator.call(marks:)
  end

  def current_one_rep_max
    training_maxes.first&.one_rep_max
  end
end
