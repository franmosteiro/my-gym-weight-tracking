# frozen_string_literal: true

class LinkExerciseOperation < ApplicationOperation
  private attr_reader(:exercise, :main_exercise_id)

  def initialize(exercise:, main_exercise_id:)
    @exercise = exercise
    @main_exercise_id = main_exercise_id
  end

  def call
    return Success({ exercise: }) if exercise.update(main_exercise_id:)

    Failure(exercise.errors.full_messages.to_sentence)
  end
end
