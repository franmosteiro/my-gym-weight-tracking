# frozen_string_literal: true

class ResultsPrefillCalculator < ApplicationCalculator
  private attr_reader(:workout)

  Row = Data.define(:reps, :kg)

  def initialize(workout:)
    @workout = workout
  end

  def call
    workout.items.index_with { |item| item.done_sets.any? ? saved_rows(item) : planned_rows(item) }
  end

  private

  def saved_rows(item)
    item.done_sets.map { |set| Row.new(reps: set.reps, kg: set.kg) }
  end

  def planned_rows(item)
    set_count = item.sets || reps_per_set(item).size.clamp(1, nil)
    Array.new(set_count) { |index| Row.new(reps: planned_reps(item, index), kg: item.target) }
  end

  def planned_reps(item, index)
    reps_per_set(item).fetch(index) { reps_per_set(item).last }
  end

  def reps_per_set(item)
    item.reps.to_s.split("-").map { |reps| reps[/\d+/] }.compact.map(&:to_i)
  end
end
