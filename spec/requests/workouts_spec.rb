# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Workouts" do
  before { ImportTrainingDataOperation.call }

  let(:items_attributes) do
    {
      "0" => { exercise_name: "bb SQUAT", sets: 2, reps: "3", pct: 90 },
      "1" => { exercise_name: "Face pull", sets: 1, reps: "12" },
      "2" => { exercise_name: "" },
    }
  end

  def plan_workout
    post(workouts_path, params: { workout: { date: Date.current, week: 2, items_attributes: } })
    Workout.sole
  end

  def record_results(workout, first_kg:)
    squat, face_pull = workout.items.to_a
    patch(
      workout_results_path(workout),
      params: { results: { squat.id => { "0" => { reps: 3, kg: first_kg } }, face_pull.id => { "0" => { reps: 12, kg: "" } } } }
    )
  end

  it "plans known and new exercises with their target load" do
    workout = plan_workout

    expect(workout.items.map { |item| item.exercise.slug }).to eq(["sentadilla", "face-pull"])
    expect(workout.items.map(&:target)).to eq([105, nil])
  end

  it "uses the main lift of the class for an exercise without one" do
    items_attributes["1"][:pct] = 50
    main_exercise_id = Exercise.find_by!(slug: "peso-muerto").id
    post(workouts_path, params: { workout: { date: Date.current, main_exercise_id:, items_attributes: } })

    expect(Workout.sole.items.map(&:target)).to eq([105, 80])
  end

  it "records the results and suggests a new record" do
    workout = plan_workout
    record_results(workout, first_kg: 110)
    follow_redirect!

    expect(workout.reload).to be_done
    expect(response.body).to include("Posible récord en sentadilla", "3 × 110 kg")
  end

  it "suggests a record that beats the estimate of a linked exercise" do
    items_attributes["0"][:exercise_name] = "Hip thrust"
    workout = plan_workout
    record_results(workout, first_kg: 160)
    follow_redirect!

    expect(response.body).to include("Posible récord en hip thrust")
  end

  it "suggests nothing when the record still stands" do
    workout = plan_workout
    record_results(workout, first_kg: 100)
    follow_redirect!

    expect(response.body).not_to include("Posible récord")
  end

  it "keeps the recorded sets when the plan is edited" do
    workout = plan_workout
    record_results(workout, first_kg: 100)
    item = workout.items.first
    patch(
      workout_path(workout),
      params: { workout: { date: Date.current,
items_attributes: { "0" => { id: item.id, exercise_name: "Sentadilla", sets: 4 } }, } }
    )

    expect(item.reload).to have_attributes(sets: 4)
    expect(item.done_sets.sole.kg).to eq(100)
  end

  it "saves nothing when one exercise is invalid" do
    items_attributes["1"][:pct] = 900
    post(workouts_path, params: { workout: { date: Date.current, items_attributes: } })

    expect(response).to have_http_status(:unprocessable_content)
    expect([Workout.count, WorkoutItem.count, Exercise.where(slug: "face-pull").count]).to eq([0, 0, 0])
  end

  it "asks for at least one set" do
    workout = plan_workout
    patch(workout_results_path(workout), params: { results: {} })
    follow_redirect!

    expect(workout.reload).to be_planned
    expect(response.body).to include("Apunta al menos una serie")
  end
end
