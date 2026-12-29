# frozen_string_literal: true

class KgFormatter
  def self.call(...)
    new(...).call
  end

  private attr_reader(:kg, :precision, :unit, :signed)

  def initialize(kg:, precision: 2, unit: " kg", signed: false)
    @kg = kg
    @precision = precision
    @unit = unit
    @signed = signed
  end

  def call
    number = ActiveSupport::NumberHelper.number_to_rounded(kg.abs, precision:, strip_insignificant_zeros: true)
    "#{sign}#{number}#{unit}"
  end

  private

  def sign
    return unless signed

    kg.negative? ? "−" : "+"
  end
end
