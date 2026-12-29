# frozen_string_literal: true

class WorkoutPhoto < ApplicationRecord
  JPEG_SIGNATURE = "\xFF\xD8\xFF".b.freeze
  MAX_SIZE = 1.megabyte

  belongs_to :workout, inverse_of: :photo

  validate :small_jpeg

  private

  def small_jpeg
    errors.add(:data, :not_a_small_jpeg) unless data.start_with?(JPEG_SIGNATURE) && data.bytesize <= MAX_SIZE
  end
end
