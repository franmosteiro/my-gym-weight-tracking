# frozen_string_literal: true

class RecordCandidatesCalculator < ApplicationCalculator
  private attr_reader(:workout)

  MOST_REPS_EPLEY_IS_RELIABLE_FOR = 10
  Candidate = Data.define(:exercise, :reps, :kg, :one_rep_max, :current_one_rep_max)

  def initialize(workout:)
    @workout = workout
  end

  def call
    workout.items.group_by(&:exercise).filter_map { |exercise, items| candidate(exercise, items) }
  end

  private

  def candidate(exercise, items)
    current = exercise.training_one_rep_max
    best = items.flat_map(&:done_sets).select { |set| reliable?(set) }.max_by(&:one_rep_max)
    return if current.nil? || best.nil? || best.one_rep_max <= current

    Candidate.new(exercise:, reps: best.reps, kg: best.kg, one_rep_max: best.one_rep_max, current_one_rep_max: current)
  end

  def reliable?(set)
    set.kg && set.reps&.between?(1, MOST_REPS_EPLEY_IS_RELIABLE_FOR)
  end
end
