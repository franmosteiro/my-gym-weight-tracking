# frozen_string_literal: true

class CreateMarkOperation < ApplicationOperation
  private attr_reader(:exercise_name, :attributes)

  def initialize(exercise_name:, attributes:)
    @exercise_name = exercise_name
    @attributes = attributes
  end

  def call
    Mark.transaction do
      result = FindOrCreateExerciseOperation.call(name: exercise_name)
      return result if result.failure?

      Success({ mark: create_mark(result.value!.fetch(:exercise)) })
    end
  rescue ActiveRecord::RecordInvalid => e
    Failure(e.record.errors.full_messages.to_sentence)
  end

  private

  def create_mark(exercise)
    exercise.marks.create!(attributes).tap { |mark| exercise.update!(uses_rm: true) if mark.rm? }
  end
end
