# frozen_string_literal: true

require "rails_helper"

RSpec.describe OneRepMaxCalculator do
  it "estimates the one rep max with Epley" do
    expect(described_class.call(kg: 80, reps: 3)).to be_within(0.001).of(87.992)
  end

  it "keeps a tested single as it is" do
    expect(described_class.call(kg: 100, reps: 1)).to eq(100)
  end
end
