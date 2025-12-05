# frozen_string_literal: true

require 'bigdecimal'

module FundLoad
  class VelocityLedger
    # Tracks per-week amount totals for each customer.
    class WeeklyActivity
      def initialize(limit:)
        @limit = limit
        @activity = Hash.new { |hash, key| hash[key] = BigDecimal('0') }
      end

      def can_accept?(attempt, effective_amount)
        totals_for(attempt) + effective_amount <= @limit
      end

      def record!(attempt, effective_amount)
        key = key_for(attempt)
        @activity[key] += effective_amount
      end

      private

      def totals_for(attempt)
        @activity[key_for(attempt)]
      end

      def key_for(attempt)
        [attempt.customer_id, attempt.date.cwyear, attempt.date.cweek]
      end
    end
  end
end
