# frozen_string_literal: true

require 'bigdecimal'

module FundLoad
  module Registries
    # Tracks whether the special prime-id sanction has already been triggered for a day.
    class PrimeIdRegistry
      MAX_PRIME_AMOUNT = BigDecimal('9999')

      def initialize(max_prime_amount: MAX_PRIME_AMOUNT)
        @max_prime_amount = max_prime_amount
        @prime_usage = Hash.new(false)
      end

      def blocked?(attempt)
        return false unless attempt.prime_id?
        return true if attempt.amount > @max_prime_amount
        return true if @prime_usage[attempt.date]

        false
      end

      def record!(attempt)
        return unless attempt.prime_id?

        @prime_usage[attempt.date] = true
      end
    end
  end
end
