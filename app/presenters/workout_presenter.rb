# frozen_string_literal: true

class WorkoutPresenter
  private attr_reader(:workout)

  def initialize(workout:)
    @workout = workout
  end

  def title
    I18n.l(workout.date, format: :weekday).upcase_first
  end

  def subtitle
    [workout.main_exercise&.name, week_text].compact.join(" · ")
  end

  def plan_text(item)
    [sets_text(item), percentage_text(item), item.notes.presence].compact.join(" · ")
  end

  def result_texts(item)
    item.done_sets.map { |set| [set.reps, kg_text(set)].compact.join(" × ") }
  end

  private

  def week_text
    "Semana #{workout.week}" if workout.week
  end

  def sets_text(item)
    [item.sets, item.reps.presence].compact.join(" × ").presence
  end

  def percentage_text(item)
    KgFormatter.call(kg: item.pct, unit: " %") if item.pct
  end

  def kg_text(set)
    KgFormatter.call(kg: set.kg) if set.kg
  end
end
