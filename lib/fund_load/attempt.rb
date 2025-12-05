# frozen_string_literal: true

require 'date'

module FundLoad
  # Domain object representing a single load attempt.
  class Attempt
    MONDAY_MULTIPLIER = 2

    attr_reader :id, :customer_id, :amount, :time, :date

    def initialize(id:, customer_id:, amount:, time:)
      @id = id
      @customer_id = customer_id
      @amount = amount
      @time = time
      @date = time.to_date
      @prime_id = nil
    end

    def monday?
      @time.wday == 1
    end

    def effective_amount
      return @effective_amount if defined?(@effective_amount)

      @effective_amount = monday? ? @amount * MONDAY_MULTIPLIER : @amount
    end

    def prime_id?
      @prime_id = prime_number?(@id.to_i) if @prime_id.nil?
      @prime_id
    end

    private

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
