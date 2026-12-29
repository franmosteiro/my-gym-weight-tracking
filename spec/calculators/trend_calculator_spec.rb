# frozen_string_literal: true

require "rails_helper"

RSpec.describe TrendCalculator do
  let(:points) do
    [[20, 100.0], [10, 101.0], [0, 102.0]].map do |days_ago, kg|
      ProgressCalculator::Point.new(date: Date.current - days_ago, kg:, reps: 1, lifted_kg: kg)
    end
  end

  it "fits the monthly pace through the dated points" do
    trend = described_class.call(points:)

    expect(trend.kg_per_month).to be_within(0.001).of(3.044)
    expect([trend.first_kg, trend.last_kg]).to match([be_within(0.001).of(100), be_within(0.001).of(102)])
  end

  it "stays silent with fewer than three dates" do
    expect(described_class.call(points: points.first(2))).to be_nil
  end
end
