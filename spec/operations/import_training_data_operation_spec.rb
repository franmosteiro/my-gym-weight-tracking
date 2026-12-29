# frozen_string_literal: true

require "rails_helper"

RSpec.describe ImportTrainingDataOperation do
  it "imports the repository data once, however many times it runs" do
    described_class.call

    expect { described_class.call }.not_to(change { [Exercise.count, Mark.count] })
    expect(Exercise.find_by!(slug: "sentadilla").current_one_rep_max).to be_within(0.1).of(116.6)
  end

  context "with a workout file" do
    around do |example|
      Dir.mktmpdir do |path|
        @directory = Pathname(path)
        FileUtils.cp_r(Rails.root.glob("db/import/*"), path)
        example.run
      end
    end

    def import(done:, exercise_name: "Sentadilla")
      items = [{ exercise_name:, sets: 1, reps: "6", pct: 75, done: }]
      @directory.join("workouts", "first.json").write({ date: Date.current, main: "sentadilla", items: }.to_json)
      described_class.call(directory: @directory)
    end

    it "plans it first and records the results when they arrive" do
      import(done: [])
      expect(Workout.sole).to be_planned

      import(done: [{ reps: 6, kg: 90 }])
      expect(Workout.sole).to be_done
      expect(WorkoutSet.sole.kg).to eq(90)
    end

    it "leaves a finished workout alone" do
      import(done: [{ reps: 6, kg: 90 }])
      import(done: [{ reps: 6, kg: 10 }])

      expect(WorkoutSet.sole.kg).to eq(90)
    end

    it "names the file that cannot be imported" do
      result = import(done: [], exercise_name: "")

      expect(result.failure).to start_with("first.json: ")
    end
  end
end
