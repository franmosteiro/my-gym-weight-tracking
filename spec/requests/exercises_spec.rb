# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Exercises" do
  before { ImportTrainingDataOperation.call }

  let(:hip_thrust) { Exercise.find_by!(slug: "hip-thrust") }
  let(:deadlift) { Exercise.find_by!(slug: "peso-muerto") }

  def save_record(exercise, kg)
    post(marks_path, params: { exercise_name: exercise.name, mark: { kind: "rm", reps: 1, kg:, date: Date.current } })
  end

  def link(exercise, main_exercise_id:)
    patch(exercise_path(exercise.slug), params: { exercise: { main_exercise_id: } })
  end

  it "uses the one rep max of the main lift for the percentages of a linked exercise" do
    save_record(deadlift, 200)
    save_record(hip_thrust, 300)
    get(root_path(exercise: "hip-thrust", percentage: 50))

    expect(response.body).to include("Exacto: 100 kg", "Peso muerto: 1RM 200 kg")
  end

  it "keeps the own record of a linked exercise for its progress" do
    save_record(hip_thrust, 210)

    expect(hip_thrust.reload.own_one_rep_max).to eq(210)
  end

  it "links another exercise to a main lift" do
    save_record(deadlift, 200)
    clean = Exercise.find_by!(slug: "clean-press")
    link(clean, main_exercise_id: deadlift.id)

    expect(clean.reload.training_one_rep_max).to eq(200)
  end

  it "refuses to link a main lift" do
    link(deadlift, main_exercise_id: Exercise.find_by!(slug: "sentadilla").id)

    expect(response).to have_http_status(:unprocessable_content)
    expect(deadlift.reload.main_exercise).to be_nil
  end
end
