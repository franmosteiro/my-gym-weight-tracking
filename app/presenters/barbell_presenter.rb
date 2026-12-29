# frozen_string_literal: true

class BarbellPresenter
  private attr_reader(:plates)

  FIRST_PLATE_X = 49
  GAP = 2
  Drawing = Data.define(:color, :height, :width)
  DRAWINGS = {
    25 => Drawing.new(color: "#d8342f", height: 92, width: 15),
    20 => Drawing.new(color: "#2563eb", height: 92, width: 13),
    15 => Drawing.new(color: "#f2b51c", height: 80, width: 12),
    10 => Drawing.new(color: "#2f9a48", height: 66, width: 11),
    5 => Drawing.new(color: "#e9e9e6", height: 50, width: 9),
    2.5 => Drawing.new(color: "#d8342f", height: 38, width: 7),
    1.25 => Drawing.new(color: "#a9adb1", height: 30, width: 6),
  }.freeze

  def initialize(plates:)
    @plates = plates
  end

  def rectangles
    drawings = plates.map { |plate| DRAWINGS.fetch(plate) }
    drawings.map.with_index do |drawing, index|
      x = FIRST_PLATE_X + drawings.first(index).sum { |previous| previous.width + GAP }
      { x:, y: 56 - (drawing.height / 2), width: drawing.width, height: drawing.height, fill: drawing.color }
    end
  end
end
