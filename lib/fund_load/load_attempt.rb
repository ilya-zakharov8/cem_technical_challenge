# frozen_string_literal: true

require 'json'
require 'time'
require 'bigdecimal'

module FundLoad
  module LoadAttempt
    module_function

    def from_json(line)
      data = JSON.parse(line, symbolize_names: true)
      build_attempt(**data)
    end

    def build_attempt(id:, customer_id:, load_amount:, time:)
      Attempt.new(
        id: id,
        customer_id: customer_id,
        amount: BigDecimal(normalize_amount(load_amount)),
        time: Time.parse(time)
      )
    end

    def normalize_amount(amount_string)
      cleaned = amount_string.gsub(/[^0-9.]/, '')
      raise ArgumentError, "Invalid load amount: #{amount_string}" if cleaned.empty?

      cleaned
    end
  end
end
