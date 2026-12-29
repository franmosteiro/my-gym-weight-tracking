# frozen_string_literal: true

class ImportTrainingDataOperation < ApplicationOperation
  DIRECTORY = Rails.root.join("db", "import")

  def call
    read("exercises.json").each.with_index { |row, position| import_exercise(row, position) }
    read("marks.json").each { |row| import_mark(row) }
    Success({ exercises: Exercise.count, marks: Mark.count })
  end

  private

  def read(filename)
    JSON.parse(DIRECTORY.join(filename).read, symbolize_names: true)
  end

  def import_exercise(row, position)
    Exercise
      .create_with(**row.slice(:name, :alias, :equip, :how,
:main), position:, main_exercise: Exercise.find_by(slug: row[:main_lift]))
      .find_or_create_by!(slug: row.fetch(:id))
  end

  def import_mark(row)
    Mark
      .create_with(**row.slice(:kind, :reps, :kg, :sets, :date, :note), exercise: Exercise.find_by!(slug: row.fetch(:ex)))
      .find_or_create_by!(uid: row.fetch(:uid))
  end
end
