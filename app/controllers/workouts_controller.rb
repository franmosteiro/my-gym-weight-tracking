# frozen_string_literal: true

class WorkoutsController < ApplicationController
  def index
    @workouts = WorkoutHistoryFinder.find
  end

  def show
    @workout = find_workout
    @record_candidates = RecordCandidatesCalculator.call(workout: @workout)
  end

  def new
    @workout = Workout.new(date: Date.current)
    3.times { @workout.items.build }
  end

  def create
    save(Workout.new, on_error: :new)
  end

  def edit
    @workout = find_workout
  end

  def update
    save(find_workout, on_error: :edit)
  end

  def destroy
    find_workout.destroy!
    redirect_to(workouts_path, notice: t("workouts.destroyed"), status: :see_other)
  end

  private

  def find_workout
    Workout.includes(items: [:exercise, :done_sets]).find(params[:id])
  end

  def save(workout, on_error:)
    result = SaveWorkoutPlanOperation.call(workout:, attributes: workout_params.merge(items_attributes: filled_in_items))
    return redirect_to(workout, notice: t("workouts.saved"), status: :see_other) if result.success?

    @workout = workout
    flash.now[:alert] = result.failure
    render(on_error, status: :unprocessable_content)
  end

  def filled_in_items
    workout_params.fetch(:items_attributes, {}).values.reject { |item| item[:id].blank? && item[:exercise_name].blank? }
  end

  def workout_params
    params.expect(
      workout: [
        :date, :week, :main_exercise_id, :notes, :photo,
        { items_attributes: [[:id, :exercise_name, :block, :sets, :reps, :pct, :notes, :_destroy]] }
      ]
    ).to_h
  end
end
