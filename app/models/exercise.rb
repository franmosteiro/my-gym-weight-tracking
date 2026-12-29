# frozen_string_literal: true

class Exercise < ApplicationRecord
  belongs_to :main_exercise, class_name: "Exercise", optional: true
  has_many :marks, dependent: :restrict_with_error
  has_many :workout_items, dependent: :restrict_with_error

  validates :slug, :name, presence: true, uniqueness: true
  validates :main_exercise_id, absence: true, if: :main?
  validates :main_percentage, numericality: { in: 1..300 }

  scope :main_lifts, -> { where(main: true).order(:position) }
  scope :trained_by_percentage, lambda {
    where(main_exercise_id: nil, id: Mark.rm.select(:exercise_id))
      .or(where(id: Mark.rm.where.not(date: nil).select(:exercise_id)))
      .or(where(main_exercise_id: Mark.rm.select(:exercise_id)))
      .order(:position)
  }

  def known_as
    [slug, name, self.alias].compact
  end

  def training_maxes
    TrainingMaxesCalculator.call(marks: up_to_date_marks).presence || estimated_training_maxes
  end

  def training_one_rep_max
    training_maxes.first&.one_rep_max
  end

  def estimated?
    training_maxes.any? { |training_max| training_max.mark.nil? }
  end

  private

  def up_to_date_marks
    main_exercise ? marks.select(&:date) : marks
  end

  def estimated_training_maxes
    main_one_rep_max = main_exercise&.training_one_rep_max
    return [] if main_one_rep_max.nil?

    [TrainingMaxesCalculator::TrainingMax.new(mark: nil, one_rep_max: main_one_rep_max * main_percentage.to_f / 100)]
  end
end
