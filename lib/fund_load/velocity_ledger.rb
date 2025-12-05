# frozen_string_literal: true

require 'bigdecimal'

module FundLoad
  require_relative 'velocity_ledger/daily_activity'
  require_relative 'velocity_ledger/weekly_activity'

  # Maintains customer velocity information for daily/weekly limits.
  class VelocityLedger
    DAILY_LIMIT = BigDecimal('5000')
    WEEKLY_LIMIT = BigDecimal('20000')
    DAILY_COUNT_LIMIT = 3
    MONDAY_MULTIPLIER = 2

    def initialize(
      daily_limit: DAILY_LIMIT,
      weekly_limit: WEEKLY_LIMIT,
      daily_count_limit: DAILY_COUNT_LIMIT,
      monday_multiplier: MONDAY_MULTIPLIER
    )
      @monday_multiplier = monday_multiplier
      @daily_activity = DailyActivity.new(limit: daily_limit, count_limit: daily_count_limit)
      @weekly_activity = WeeklyActivity.new(limit: weekly_limit)
    end

    def effective_amount_for(attempt)
      attempt.monday? ? attempt.amount * @monday_multiplier : attempt.amount
    end

    # Assumption: only successful loads count toward the "maximum of 3 load attempts per day" limit,
    # because counting declined loads would permanently lock a customer regardless of outcome.
    def can_accept?(attempt, effective_amount)
      @daily_activity.can_accept?(attempt, effective_amount) &&
        @weekly_activity.can_accept?(attempt, effective_amount)
    end

    def record!(attempt, effective_amount)
      @daily_activity.record!(attempt, effective_amount)
      @weekly_activity.record!(attempt, effective_amount)
    end
  end
end
