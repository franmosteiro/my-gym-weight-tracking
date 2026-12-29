# frozen_string_literal: true

class RecordResultsOperation < ApplicationOperation
  private attr_reader(:workout, :sets_by_item_id)

  def initialize(workout:, sets_by_item_id:)
    @workout = workout
    @sets_by_item_id = sets_by_item_id
  end

  def call
    return Failure("Apunta al menos una serie") if sets_by_item_id.values.flatten.all? { |set| blank?(set) }

    Workout.transaction do
      workout.items.each { |item| replace_sets(item) }
      workout.done!
    end
    Success({ workout: })
  rescue ActiveRecord::RecordInvalid => e
    Failure(e.record.errors.full_messages.to_sentence)
  end

  private

  def replace_sets(item)
    item.done_sets.destroy_all
    sets_by_item_id.fetch(item.id, []).reject { |set| blank?(set) }.each.with_index do |set, position|
      item.done_sets.create!(**set.symbolize_keys, position:)
    end
  end

  def blank?(set)
    set.values.all?(&:blank?)
  end
end
