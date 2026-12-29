# frozen_string_literal: true

class ExercisePresenter
  private attr_reader(:exercise)

  delegate :name, :slug, :main, :main_exercise, :how, :equip, :to_param, to: :exercise

  def initialize(exercise:)
    @exercise = exercise
  end

  def search_text
    exercise.known_as.join(" ").parameterize(separator: " ")
  end

  def by_one_rep_max?
    exercise.marks.any?(&:rm?)
  end

  def headline
    return KgFormatter.call(kg: exercise.current_one_rep_max, precision: 1) if by_one_rep_max?

    KgFormatter.call(kg: points.last.kg) if points.any?
  end

  def headline_label
    return "Último peso" unless by_one_rep_max?

    exercise.estimated? ? "1RM estimado" : "1RM"
  end

  def main_lift_text
    return "Sin principal: su % necesita un récord propio" unless main_exercise

    "#{KgFormatter.call(kg: exercise.main_percentage, unit: " %")} de #{main_exercise.name.downcase_first}"
  end

  def points
    @points ||= ProgressCalculator.call(marks: exercise.marks, done_sets:, by_one_rep_max: by_one_rep_max?)
  end

  def improvement
    KgFormatter.call(kg: gained_kg, precision: 1, signed: true) if points.many?
  end

  def improvement_percentage
    KgFormatter.call(kg: gained_kg / points.first.kg * 100, precision: 1, unit: " %", signed: true) if points.many?
  end

  def pace
    KgFormatter.call(kg: trend.kg_per_month, precision: 1, signed: true) if trend
  end

  def chart_points
    timed_or_all = timed? ? dated_points : points
    timed_or_all.map { |point| { day: point.date&.jd, kg: point.kg.round(1), label: date_text(point.date) } }
  end

  def chart_trend
    [trend.first_kg, trend.last_kg] if trend
  end

  def timed?
    dated_points.many?
  end

  def period_text
    days = (dated_points.last.date - dated_points.first.date).to_i
    "#{dated_points.size} registros en #{days} días"
  end

  def marks
    exercise.marks.sort_by(&:chronological_position).reverse
  end

  def date_text(date)
    date ? I18n.l(date, format: :short_with_year) : "Sin fecha"
  end

  private

  def done_sets
    WorkoutSet.includes(workout_item: :workout).where(workout_items: { exercise_id: exercise.id })
  end

  def dated_points
    points.select(&:date)
  end

  def trend
    @trend ||= TrendCalculator.call(points:)
  end

  def gained_kg
    points.last.kg - points.first.kg
  end
end
