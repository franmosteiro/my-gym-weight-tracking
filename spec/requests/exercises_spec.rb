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

  it "raises the linked exercise when its main lift improves" do
    save_record(deadlift, 200)
    get(root_path(exercise: "hip-thrust", percentage: 50))

    expect(response.body).to include("Exacto: 122 kg", "122 % de peso muerto")
  end

  it "prefers a dated record of its own over the estimate" do
    save_record(hip_thrust, 210)

    expect(hip_thrust.reload).to have_attributes(current_one_rep_max: 210, estimated?: false)
  end

  it "links a new exercise to a main lift so it can use percentages" do
    lunges = Exercise.find_by!(slug: "lunges-barra")
    link(lunges, main_exercise_id: deadlift.id, main_percentage: 50)
    save_record(deadlift, 200)

    expect(lunges.reload.current_one_rep_max).to eq(100)
  end

  it "asks for the percentage of the main lift" do
    link(hip_thrust, main_exercise_id: deadlift.id, main_percentage: "")

    expect(response).to have_http_status(:unprocessable_content)
    expect(hip_thrust.reload.main_percentage).to eq(122)
  end
end
