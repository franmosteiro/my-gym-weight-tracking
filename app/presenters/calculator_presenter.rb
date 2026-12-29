# frozen_string_literal: true

class CalculatorPresenter
  TABLE_PERCENTAGES = 100.step(50, -5).to_a.freeze

  attr_reader :exercise, :exercises, :percentage, :bar, :step

  def initialize(exercise:, exercises:, percentage:, bar:, step:, base_index:)
    @exercise = exercise
    @exercises = exercises
    @percentage = percentage
    @bar = bar
    @step = step
    @base_index = base_index
  end

  def base_index
    @base_index.clamp(0, training_maxes.size - 1)
  end

  def base_options
    training_maxes.each_with_index.map { |training_max, index| [base_label(training_max), index] }
  end

  def percentage_text
    KgFormatter.call(kg: percentage, precision: 1, unit: "")
  end

  def load
    load_at(percentage)
  end

  def table
    TABLE_PERCENTAGES.map { |row_percentage| [row_percentage, load_at(row_percentage)] }
  end

  private

  def training_maxes
    @training_maxes ||= exercise.training_maxes
  end

  def load_at(row_percentage)
    exact_kg = training_maxes.fetch(base_index).one_rep_max * row_percentage / 100
    BarLoadCalculator.call(exact_kg:, bar:, step:)
  end

  def main_lift_text
    "#{KgFormatter.call(kg: exercise.main_percentage, unit: " %")} de #{exercise.main_exercise.name.downcase_first}"
  end

  def base_label(training_max)
    mark = training_max.mark
    one_rep_max = KgFormatter.call(kg: training_max.one_rep_max, precision: 1)
    return "1RM #{one_rep_max} · #{main_lift_text}" if mark.nil?
    return "1RM #{one_rep_max} · anotado" if mark.reps == 1

    "1RM #{one_rep_max} · Epley desde #{mark.reps}RM de #{KgFormatter.call(kg: mark.kg)}"
  end
end
