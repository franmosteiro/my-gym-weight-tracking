# frozen_string_literal: true

class BarLoadCalculator < ApplicationCalculator
  private attr_reader(:exact_kg, :bar, :step)

  PLATES = [25, 20, 15, 10, 5, 2.5, 1.25].freeze
  BarLoad = Data.define(:exact, :total, :plates, :missing_per_side)

  def initialize(exact_kg:, bar: 20.0, step: 2.5)
    @exact_kg = exact_kg
    @bar = bar
    @step = step
  end

  def call
    total = [(exact_kg / step).round * step, bar].max
    plates, missing_per_side = split_into_plates((total - bar) / 2)
    BarLoad.new(exact: exact_kg, total:, plates:, missing_per_side:)
  end

  private

  def split_into_plates(kg_per_side)
    PLATES.reduce([[], kg_per_side]) do |(plates, remaining), plate|
      count = (remaining / plate).floor
      [plates + ([plate] * count), remaining - (plate * count)]
    end
  end
end
