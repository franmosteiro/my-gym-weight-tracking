# frozen_string_literal: true

class WorkoutHistoryFinder < ApplicationFinder
  def find
    Workout.includes(:main_exercise, items: :exercise).order(date: :desc, id: :desc)
  end
end
