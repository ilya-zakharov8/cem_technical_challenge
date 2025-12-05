# frozen_string_literal: true

require 'json'
require 'time'
require 'date'
require 'bigdecimal'

module FundLoad
  # Represents a single load attempt parsed from the input stream.
  class LoadAttempt
    attr_reader :id, :customer_id, :amount, :time, :date

    def self.from_json(line)
      data = JSON.parse(line, symbolize_names: true)
      new(**data)
    end

    def initialize(id:, customer_id:, load_amount:, time:)
      @id = id
      @customer_id = customer_id
      @amount = BigDecimal(normalize_amount(load_amount))
      @time = Time.parse(time)
      @date = @time.to_date
      @prime_id = nil
    end

    def monday?
      @time.wday == 1
    end

    def prime_id?
      @prime_id = prime_number?(@id.to_i) if @prime_id.nil?
      @prime_id
    end

    private

    def normalize_amount(amount_string)
      cleaned = amount_string.gsub(/[^0-9.]/, '')
      raise ArgumentError, "Invalid load amount: #{amount_string}" if cleaned.empty?

      cleaned
    end

    def prime_number?(number)
      return false if number < 2
      return true if number == 2
      return false if (number % 2).zero?

      limit = Math.sqrt(number).floor
      candidate = 3
      while candidate <= limit
        return false if (number % candidate).zero?

        candidate += 2
      end
      true
    end
  end
end
