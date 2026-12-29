# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Exercises" do
  before { ImportTrainingDataOperation.call }

  let(:hip_thrust) { Exercise.find_by!(slug: "hip-thrust") }
  let(:deadlift) { Exercise.find_by!(slug: "peso-muerto") }

  def save_record(exercise, kg)
    post(marks_path, params: { exercise_name: exercise.name, mark: { kind: "rm", reps: 1, kg:, date: Date.current } })
  end

  def link(exercise, main_exercise_id:, main_percentage:)
    patch(exercise_path(exercise.slug), params: { exercise: { main_exercise_id:, main_percentage: } })
  end

  it "raises the estimate of a linked exercise when its main lift improves" do
    save_record(deadlift, 200)
    get(root_path(exercise: "hip-thrust", percentage: 50))

    expect(response.body).to include("Exacto: 103 kg", "1RM 206 kg · 103 % de peso muerto")
  end

  it "prefers a dated record of its own over the estimate" do
    save_record(hip_thrust, 210)
    save_record(deadlift, 300)

    expect(hip_thrust.reload).to have_attributes(training_one_rep_max: 210, estimated?: false)
  end

  it "links another exercise to a main lift" do
    save_record(deadlift, 200)
    clean = Exercise.find_by!(slug: "clean-press")
    link(clean, main_exercise_id: deadlift.id, main_percentage: 40)

    expect(clean.reload.training_one_rep_max).to eq(80)
  end

  it "refuses to link a main lift" do
    link(deadlift, main_exercise_id: Exercise.find_by!(slug: "sentadilla").id, main_percentage: 100)

    expect(response).to have_http_status(:unprocessable_content)
    expect(deadlift.reload.main_exercise).to be_nil
  end

  it "asks for the percentage of the main lift" do
    link(hip_thrust, main_exercise_id: deadlift.id, main_percentage: "")

    expect(response).to have_http_status(:unprocessable_content)
    expect(hip_thrust.reload.main_percentage).to eq(103)
  end

  it "leaves a linked exercise out of the calculator when its main lift has no record" do
    deadlift.marks.destroy_all

    expect(Exercise.trained_by_percentage).not_to include(hip_thrust)
  end
end
