# frozen_string_literal: true

result = ImportTrainingDataOperation.call
abort(result.failure) if result.failure?
