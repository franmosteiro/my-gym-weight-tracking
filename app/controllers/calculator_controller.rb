# frozen_string_literal: true

class CalculatorController < ApplicationController
  DEFAULTS = { exercise: "press-banca", percentage: 75, bar: 20, step: 2.5, base: 0 }.freeze

  def show
    remember_choices
    exercise = Exercise.trained_by_percentage.find_by!(slug: choices.fetch("exercise"))
    @calculator = CalculatorPresenter.new(
      exercise:,
      exercises: Exercise.trained_by_percentage,
      percentage: choices.fetch("percentage").to_f.clamp(5, 120),
      bar: choices.fetch("bar").to_f,
      step: choices.fetch("step").to_f.clamp(1, 10),
      base_index: params.fetch(:base, 0).to_i
    )
  end

  private

  def choices
    @choices ||= DEFAULTS.stringify_keys.merge(remembered_choices, requested_choices)
  end

  def remember_choices
    cookies.permanent[:calculator] = { value: choices.except("base").to_json, httponly: true }
  end

  def remembered_choices
    JSON.parse(cookies.fetch(:calculator, "{}")).slice(*DEFAULTS.stringify_keys.keys)
  end

  def requested_choices
    params.permit(*DEFAULTS.keys).to_h.compact_blank
  end
end
