# frozen_string_literal: true

class OneRepMaxCalculator < ApplicationCalculator
  private attr_reader(:kg, :reps)

  EPLEY_FACTOR = 0.0333

  def initialize(kg:, reps:)
    @kg = kg
    @reps = reps
  end

  def call
    return kg.to_f if reps == 1

    kg.to_f * (1 + (EPLEY_FACTOR * reps))
  end
end
