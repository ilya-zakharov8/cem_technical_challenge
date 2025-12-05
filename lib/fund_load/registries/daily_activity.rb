# frozen_string_literal: true

require 'bigdecimal'
require_relative 'base_registry'

module FundLoad
  module Registries
    # Tracks per-day amount and count totals for each customer.
    class DailyActivity < BaseRegistry
      DAILY_LIMIT = BigDecimal('5000')
      DAILY_COUNT_LIMIT = 3

      def initialize(limit: DAILY_LIMIT, count_limit: DAILY_COUNT_LIMIT)
        super()
        @limit = limit
        @count_limit = count_limit
        @activity = Hash.new { |hash, key| hash[key] = { amount: BigDecimal('0'), count: 0 } }
      end

      def can_accept?(attempt)
        totals = totals_for(attempt)
        return false if totals[:count] >= count_limit
        return false if totals[:amount] + attempt.effective_amount > limit

        true
      end

      def record!(attempt)
        totals = totals_for(attempt)
        totals[:count] += 1
        totals[:amount] += attempt.effective_amount
      end

      private

      attr_reader :limit, :count_limit

      def totals_for(attempt)
        @activity[[attempt.customer_id, attempt.date]]
      end
    end
  end
end
