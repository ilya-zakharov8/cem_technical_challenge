# frozen_string_literal: true

require 'bigdecimal'

module FundLoad
  class VelocityLedger
    # Tracks per-week amount totals for each customer.
    class WeeklyActivity
      WEEKLY_LIMIT = BigDecimal('20000')

      def initialize(limit: WEEKLY_LIMIT)
        @limit = limit
        @activity = Hash.new { |hash, key| hash[key] = BigDecimal('0') }
      end

      def can_accept?(attempt)
        totals_for(attempt) + attempt.effective_amount <= limit
      end

      def record!(attempt)
        key = key_for(attempt)
        @activity[key] += attempt.effective_amount
      end

      private

      attr_reader :limit

      def totals_for(attempt)
        @activity[key_for(attempt)]
      end

      def key_for(attempt)
        [attempt.customer_id, attempt.date.cwyear, attempt.date.cweek]
      end
    end
  end
end
