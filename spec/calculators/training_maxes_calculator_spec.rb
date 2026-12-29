# frozen_string_literal: true

require "rails_helper"

RSpec.describe TrainingMaxesCalculator do
  let(:undated_triple) { Mark.new(id: 1, kind: :rm, reps: 3, kg: 90) }
  let(:undated_single) { Mark.new(id: 2, kind: :rm, reps: 1, kg: 100) }

  it "prefers the tested single when nothing has a date" do
    maxes = described_class.call(marks: [undated_triple, undated_single])

    expect(maxes.map(&:mark)).to eq([undated_single, undated_triple])
  end

  it "prefers the most recent record over an older single" do
    recent_triple = Mark.new(id: 3, kind: :rm, reps: 3, kg: 95, date: Date.current)

    maxes = described_class.call(marks: [recent_triple, undated_single, undated_triple])

    expect(maxes.map(&:mark)).to eq([recent_triple, undated_single])
  end

  it "ignores working sets" do
    working_set = Mark.new(id: 4, kind: :working_set, reps: 1, kg: 200)

    expect(described_class.call(marks: [working_set])).to be_empty
  end
end
