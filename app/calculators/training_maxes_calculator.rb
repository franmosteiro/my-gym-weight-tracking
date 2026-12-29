# frozen_string_literal: true

class TrainingMaxesCalculator < ApplicationCalculator
  private attr_reader(:marks)

  TrainingMax = Data.define(:mark, :one_rep_max)

  def initialize(marks:)
    @marks = marks
  end

  def call
    latest_mark_per_reps
      .sort_by { |mark| [-mark.day_number, mark.reps] }
      .map { |mark| TrainingMax.new(mark:, one_rep_max: mark.one_rep_max) }
  end

  private

  def latest_mark_per_reps
    marks.select(&:rm?).sort_by(&:chronological_position).index_by(&:reps).values
  end
end
