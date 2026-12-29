# frozen_string_literal: true

class ProgressCalculator < ApplicationCalculator
  private attr_reader(:marks, :done_sets, :by_one_rep_max)

  Point = Data.define(:date, :kg, :reps, :lifted_kg)

  def initialize(marks:, done_sets:, by_one_rep_max:)
    @marks = marks.sort_by(&:chronological_position).select(&:kg)
    @done_sets = done_sets
    @by_one_rep_max = by_one_rep_max
  end

  def call
    undated_points + best_per_day(dated_points)
  end

  private

  def undated_points
    undated = relevant_marks.reject(&:date)
    tested = undated.select { |mark| mark.reps == 1 }
    chosen = by_one_rep_max && tested.any? ? tested : undated
    chosen.map { |mark| point_from_mark(mark) }
  end

  def dated_points
    from_marks = relevant_marks.select(&:date).map { |mark| point_from_mark(mark) }
    by_one_rep_max ? from_marks : from_marks + workout_points
  end

  def workout_points
    done_sets.select(&:kg).map do |set|
      Point.new(date: set.workout_item.workout.date, kg: set.kg.to_f, reps: set.reps, lifted_kg: set.kg.to_f)
    end
  end

  def relevant_marks
    by_one_rep_max ? marks.select(&:rm?) : marks
  end

  def point_from_mark(mark)
    kg = by_one_rep_max ? mark.one_rep_max : mark.kg.to_f
    Point.new(date: mark.date, kg:, reps: mark.reps, lifted_kg: mark.kg.to_f)
  end

  def best_per_day(points)
    points.group_by(&:date).sort.map { |_date, same_day| same_day.max_by(&:kg) }
  end
end
