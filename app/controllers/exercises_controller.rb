# frozen_string_literal: true

class ExercisesController < ApplicationController
  def index
    exercises = Exercise.includes(:marks, main_exercise: :marks).order(:position)
    @exercises = exercises.map { |exercise| ExercisePresenter.new(exercise:) }
  end

  def show
    @exercise = ExercisePresenter.new(exercise:)
  end

  def edit
    @exercise = exercise
  end

  def update
    result = LinkExerciseOperation.call(exercise:, **exercise_params.to_h.symbolize_keys)
    return redirect_to(exercise_path(exercise.slug), notice: t("exercises.saved"), status: :see_other) if result.success?

    @exercise = exercise
    flash.now[:alert] = result.failure
    render(:edit, status: :unprocessable_content)
  end

  private

  def exercise
    @exercise_record ||= Exercise.find_by!(slug: params[:slug])
  end

  def exercise_params
    params.expect(exercise: [:main_exercise_id, :main_percentage])
  end
end
