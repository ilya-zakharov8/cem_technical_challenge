# frozen_string_literal: true

require 'bigdecimal'
require_relative 'base_registry'

module FundLoad
  module Registries
    # Tracks whether the special prime-id sanction has already been triggered for a day.
    class PrimeIdRegistry < BaseRegistry
      MAX_PRIME_AMOUNT = BigDecimal('9999')

      def initialize(max_prime_amount: MAX_PRIME_AMOUNT)
        super()
        @max_prime_amount = max_prime_amount
        @prime_usage = Hash.new(false)
      end

      def can_accept?(attempt)
        return true unless attempt.prime_id?
        return false if attempt.amount > max_prime_amount
        return false if prime_usage_on?(attempt)

        true
      end

      def blocked?(attempt)
        !can_accept?(attempt)
      end

      def record!(attempt)
        return unless attempt.prime_id?

        @prime_usage[attempt.date] = true
      end

      private

      attr_reader :max_prime_amount

      def prime_usage_on?(attempt)
        @prime_usage[attempt.date]
      end
    end
  end
end
