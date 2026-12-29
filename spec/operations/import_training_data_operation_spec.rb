# frozen_string_literal: true

require "rails_helper"

RSpec.describe ImportTrainingDataOperation do
  it "imports the repository data once, however many times it runs" do
    described_class.call

    expect { described_class.call }.not_to(change { [Exercise.count, Mark.count] })
    expect(Exercise.find_by!(slug: "sentadilla").training_one_rep_max).to be_within(0.1).of(116.6)
  end
end
