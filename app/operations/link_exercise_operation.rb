# frozen_string_literal: true

class LinkExerciseOperation < ApplicationOperation
  private attr_reader(:exercise, :main_exercise_id, :main_percentage)

  def initialize(exercise:, main_exercise_id:, main_percentage:)
    @exercise = exercise
    @main_exercise_id = main_exercise_id
    @main_percentage = main_percentage
  end

  def call
    return Success({ exercise: }) if exercise.update(main_exercise_id:, main_percentage:)

    Failure(exercise.errors.full_messages.to_sentence)
  end
end
