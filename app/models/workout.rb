# frozen_string_literal: true

class Workout < ApplicationRecord
  enum :status, { planned: "planned", done: "done" }, validate: true

  belongs_to :main_exercise, class_name: "Exercise", optional: true
  has_many :items, -> { order(:position) }, class_name: "WorkoutItem", inverse_of: :workout, dependent: :destroy
  has_one :photo, class_name: "WorkoutPhoto", inverse_of: :workout, dependent: :destroy, autosave: true
  accepts_nested_attributes_for :items, allow_destroy: true

  validates :date, presence: true
  validates :week, inclusion: { in: 1..6 }, allow_nil: true
end
