# frozen_string_literal: true

class ApplicationOperation
  include Dry::Monads[:result]

  def self.call(...)
    new(...).call
  end
end
