# frozen_string_literal: true

namespace :training do
  desc "Import exercises, marks and workouts from db/import; safe to repeat"
  task import: :environment do
    result = ImportTrainingDataOperation.call
    abort(result.failure) if result.failure?

    puts "Marcas: #{result.value!.fetch(:marks)}. Clases: #{result.value!.fetch(:workouts)}."
  end
end
