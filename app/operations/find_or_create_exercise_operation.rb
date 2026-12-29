# frozen_string_literal: true

class FindOrCreateExerciseOperation < ApplicationOperation
  private attr_reader(:name)

  def initialize(name:)
    @name = name.to_s.squish
  end

  def call
    return Failure("Falta el nombre del ejercicio") if key.blank?

    Success({ exercise: known_exercise || create_exercise })
  end

  private

  def known_exercise
    Exercise.order(:position).find { |exercise| exercise.known_as.any? { |known_name| normalize(known_name) == key } }
  end

  def create_exercise
    Exercise.create!(slug: key.tr(" ", "-"), name:, position: Exercise.maximum(:position).to_i + 1)
  end

  def key
    normalize(name)
  end

  def normalize(text)
    text.parameterize(separator: " ")
  end
end
