# frozen_string_literal: true

require "rails_helper"

RSpec.describe BarLoadCalculator do
  it "rounds to the nearest step and splits the plates per side" do
    load = described_class.call(exact_kg: 66.0)

    expect(load).to have_attributes(total: 65, plates: [20, 2.5], missing_per_side: 0)
  end

  it "never goes below the empty bar" do
    expect(described_class.call(exact_kg: 12.0)).to have_attributes(total: 20, plates: [])
  end

  it "repeats plates when the load needs it" do
    expect(described_class.call(exact_kg: 128.0).plates).to eq([25, 25, 2.5, 1.25])
  end
end
