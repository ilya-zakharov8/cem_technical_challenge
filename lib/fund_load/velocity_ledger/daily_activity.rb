# frozen_string_literal: true

require 'bigdecimal'

module FundLoad
  class VelocityLedger
    # Tracks per-day amount and count totals for each customer.
    class DailyActivity
      def initialize(limit:, count_limit:)
        @limit = limit
        @count_limit = count_limit
        @activity = Hash.new { |hash, key| hash[key] = { amount: BigDecimal('0'), count: 0 } }
      end

      def can_accept?(attempt, effective_amount)
        totals = totals_for(attempt)
        return false if totals[:count] >= @count_limit
        return false if totals[:amount] + effective_amount > @limit

        true
      end

      def record!(attempt, effective_amount)
        totals = totals_for(attempt)
        totals[:count] += 1
        totals[:amount] += effective_amount
      end

      private

      def totals_for(attempt)
        @activity[[attempt.customer_id, attempt.date]]
      end
    end
  end
end
