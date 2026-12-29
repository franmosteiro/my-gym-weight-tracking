# frozen_string_literal: true

class SaveWorkoutPlanOperation < ApplicationOperation
  private attr_reader(:workout, :attributes)

  def initialize(workout:, attributes:)
    @workout = workout
    @attributes = attributes.deep_symbolize_keys
  end

  def call
    Workout.transaction do
      workout.assign_attributes(**attributes.except(:items_attributes, :photo), items_attributes:)
      attach_photo if attributes[:photo]
      workout.items.each { |item| plan_target(item) }
      workout.save!
    end
    Success({ workout: })
  rescue ActiveRecord::RecordInvalid => e
    Failure(e.record.errors.full_messages.to_sentence)
  end

  private

  def attach_photo
    photo = workout.photo || workout.build_photo
    photo.data = attributes.fetch(:photo).read
  end

  def items_attributes
    item_rows.map.with_index do |item, position|
      item.except(:exercise_name).merge(exercise: exercise_named(item.fetch(:exercise_name)), position:)
    end
  end

  def item_rows
    attributes.fetch(:items_attributes, [])
  end

  def exercise_named(name)
    result = FindOrCreateExerciseOperation.call(name:)
    result.value!.fetch(:exercise) if result.success?
  end

  def plan_target(item)
    return if item.done_sets.any?

    one_rep_max = item.exercise&.training_one_rep_max || workout.main_exercise&.training_one_rep_max
    item.target = item.pct && one_rep_max && BarLoadCalculator.call(exact_kg: one_rep_max * item.pct.to_f / 100).total
  end
end
