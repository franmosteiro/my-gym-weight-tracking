# frozen_string_literal: true

class MarksController < ApplicationController
  def new
    @mark = Mark.new(kind: :rm, date: Date.current)
    @exercise_name = params[:exercise_name]
  end

  def create
    result = CreateMarkOperation.call(exercise_name: params[:exercise_name], attributes: mark_params.to_h)
    if result.success?
      return redirect_to(exercise_path(result.value!.fetch(:mark).exercise.slug), notice: t("marks.saved"), status: :see_other)
    end

    @mark = Mark.new(mark_params)
    @exercise_name = params[:exercise_name]
    flash.now[:alert] = result.failure
    render(:new, status: :unprocessable_content)
  end

  def destroy
    mark = Mark.find(params[:id])
    mark.destroy!
    redirect_to(exercise_path(mark.exercise.slug), notice: t("marks.destroyed"), status: :see_other)
  end

  private

  def mark_params
    params.expect(mark: [:kind, :reps, :kg, :date, :note])
  end
end
