# frozen_string_literal: true

require "rails_helper"

RSpec.describe ResultsPrefillCalculator do
  def planned_rows(**item_attributes)
    workout = Workout.new
    item = workout.items.build(**item_attributes)
    described_class.call(workout:).fetch(item).map(&:to_h)
  end

  it "repeats the planned reps and target for every set" do
    expect(planned_rows(sets: 2, reps: "6", target: 87.5)).to eq([{ reps: 6, kg: 87.5 }] * 2)
  end

  it "follows a descending rep scheme" do
    expect(planned_rows(reps: "5-5-3-3").pluck(:reps)).to eq([5, 5, 3, 3])
  end

  it "takes the reps of one side" do
    expect(planned_rows(sets: 1, reps: "8/8").pluck(:reps)).to eq([8])
  end

  it "offers one empty row when nothing was planned" do
    expect(planned_rows).to eq([{ reps: nil, kg: nil }])
  end
end
