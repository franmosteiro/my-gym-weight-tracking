# frozen_string_literal: true

class TrendCalculator < ApplicationCalculator
  private attr_reader(:points)

  MINIMUM_DATES = 3
  DAYS_PER_MONTH = 30.44
  Trend = Data.define(:kg_per_month, :first_kg, :last_kg)

  def initialize(points:)
    @points = points.select(&:date)
  end

  def call
    return if points.size < MINIMUM_DATES

    Trend.new(kg_per_month: slope * DAYS_PER_MONTH, first_kg: kg_on(days.first), last_kg: kg_on(days.last))
  end

  private

  def slope
    covariance = days.zip(kilos).sum { |day, kg| (day - mean(days)) * (kg - mean(kilos)) }
    covariance / days.sum { |day| (day - mean(days))**2 }
  end

  def kg_on(day)
    mean(kilos) + (slope * (day - mean(days)))
  end

  def days
    points.map { |point| point.date.jd }
  end

  def kilos
    points.map(&:kg)
  end

  def mean(values)
    values.sum.to_f / values.size
  end
end
