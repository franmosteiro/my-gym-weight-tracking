# frozen_string_literal: true

class ResultsController < ApplicationController
  def edit
    @workout = find_workout
    @prefill = ResultsPrefillCalculator.call(workout: @workout)
  end

  def update
    workout = find_workout
    result = RecordResultsOperation.call(workout:, sets_by_item_id: sets_by_item_id(workout))
    if result.failure?
      return redirect_to(edit_workout_results_path(workout), alert: result.failure, status: :see_other)
    end

    redirect_to(workout, notice: t("results.saved"), status: :see_other)
  end

  private

  def find_workout
    Workout.includes(items: [:exercise, :done_sets]).find(params[:workout_id])
  end

  def sets_by_item_id(workout)
    workout.items.to_h do |item|
      rows = params.fetch(:results, {}).fetch(item.id.to_s, {}).values
      [item.id, rows.map { |row| row.permit(:reps, :kg).to_h }]
    end
  end
end
