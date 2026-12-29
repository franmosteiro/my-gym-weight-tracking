# frozen_string_literal: true

class ExercisesController < ApplicationController
  def index
    @exercises = Exercise.includes(:marks).order(:position).map { |exercise| ExercisePresenter.new(exercise:) }
  end

  def show
    @exercise = ExercisePresenter.new(exercise: Exercise.find_by!(slug: params[:slug]))
  end
end
