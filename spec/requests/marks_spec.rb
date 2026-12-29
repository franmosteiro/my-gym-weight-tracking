# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Marks" do
  before { ImportTrainingDataOperation.call }

  it "changes the percentages when a new record is saved" do
    post(marks_path, params: { exercise_name: "press banca", mark: { kind: "rm", reps: 1, kg: 100, date: Date.current } })
    get(root_path(exercise: "press-banca", percentage: 80))

    expect(response.body).to include("Exacto: 80 kg")
  end

  it "explains what is missing in a record" do
    post(marks_path, params: { exercise_name: "press banca", mark: { kind: "rm", reps: 1, kg: "", date: Date.current } })

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("Peso no puede estar en blanco")
  end

  it "deletes a mark" do
    mark = Mark.create!(exercise: Exercise.first, kind: :working_set, reps: 5, kg: 50)

    expect { delete(mark_path(mark)) }.to change(Mark, :count).by(-1)
  end
end
