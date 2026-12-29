# frozen_string_literal: true

class LastKgFinder < ApplicationFinder
  private attr_reader(:exercise)

  def initialize(exercise:)
    @exercise = exercise
  end

  def find
    last_workout_kg || exercise.marks.where.not(kg: nil).order(:date, :id).last&.kg
  end

  private

  def last_workout_kg
    WorkoutSet
      .joins(workout_item: :workout)
      .where(workout_items: { exercise_id: exercise.id })
      .where.not(kg: nil)
      .order("workouts.date", :id)
      .last&.kg
  end
end
