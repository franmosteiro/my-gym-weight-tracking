# frozen_string_literal: true

class ImportTrainingDataOperation < ApplicationOperation
  private attr_reader(:directory)

  def initialize(directory: Rails.root.join("db", "import"))
    @directory = directory
  end

  def call
    read("exercises.json").each.with_index { |row, position| import_exercise(row, position) }
    read("marks.json").each { |row| import_mark(row) }
    errors = directory.glob("workouts/*.json").sort.filter_map { |file| import_workout(file) }
    return Failure(errors.join("\n")) if errors.any?

    Success({ marks: Mark.count, workouts: Workout.count })
  end

  private

  def read(filename)
    JSON.parse(directory.join(filename).read, symbolize_names: true)
  end

  def import_exercise(row, position)
    Exercise
      .create_with(**row.slice(:name, :alias, :equip, :how, :main), uses_rm: row.fetch(:rm, false), position:, **main_lift(row))
      .find_or_create_by!(slug: row.fetch(:id))
  end

  def main_lift(row)
    { main_exercise: Exercise.find_by(slug: row[:main_lift]), main_percentage: row[:main_percentage] }
  end

  def import_mark(row)
    Mark
      .create_with(**row.slice(:kind, :reps, :kg, :sets, :date, :note), exercise: Exercise.find_by!(slug: row.fetch(:ex)))
      .find_or_create_by!(uid: row.fetch(:uid))
  end

  def import_workout(file)
    data = JSON.parse(file.read, symbolize_names: true)
    workout = Workout.find_or_initialize_by(uid: file.basename(".json").to_s)
    result = import_plan(workout, data) if workout.new_record?
    result = import_results(workout, data) if workout.persisted? && workout.planned? && results?(data)
    "#{file.basename}: #{result.failure}" if result&.failure?
  end

  def import_plan(workout, data)
    main_exercise = Exercise.find_by(slug: data[:main])
    items_attributes = data.fetch(:items).map { |item| item.except(:done) }
    SaveWorkoutPlanOperation.call(
      workout:, attributes: { **data.slice(:date, :week, :notes), main_exercise_id: main_exercise&.id, items_attributes: }
    )
  end

  def import_results(workout, data)
    done_sets = data.fetch(:items).map { |item| item.fetch(:done, []) }
    RecordResultsOperation.call(workout:, sets_by_item_id: workout.items.reload.map(&:id).zip(done_sets).to_h)
  end

  def results?(data)
    data.fetch(:items).any? { |item| item.fetch(:done, []).any? }
  end
end
