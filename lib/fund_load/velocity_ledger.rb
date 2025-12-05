# frozen_string_literal: true

require 'bigdecimal'

module FundLoad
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
      @daily_limit = daily_limit
      @weekly_limit = weekly_limit
      @daily_count_limit = daily_count_limit
      @monday_multiplier = monday_multiplier
      @daily_activity = Hash.new { |hash, key| hash[key] = { amount: BigDecimal('0'), count: 0 } }
      @weekly_activity = Hash.new { |hash, key| hash[key] = BigDecimal('0') }
    end

    def effective_amount_for(attempt)
      attempt.monday? ? attempt.amount * @monday_multiplier : attempt.amount
    end

    # Assumption: only successful loads count toward the "maximum of 3 load attempts per day" limit,
    # because counting declined loads would permanently lock a customer regardless of outcome.
    def can_accept?(attempt, effective_amount)
      daily_key = day_key(attempt)
      weekly_key = week_key(attempt)
      daily_totals = @daily_activity[daily_key]

      return false if daily_totals[:count] >= @daily_count_limit
      return false if daily_totals[:amount] + effective_amount > @daily_limit
      return false if @weekly_activity[weekly_key] + effective_amount > @weekly_limit

      true
    end

    def record!(attempt, effective_amount)
      daily_key = day_key(attempt)
      weekly_key = week_key(attempt)
      daily_totals = @daily_activity[daily_key]

      daily_totals[:count] += 1
      daily_totals[:amount] += effective_amount
      @weekly_activity[weekly_key] += effective_amount
    end

    private

    def day_key(attempt)
      [attempt.customer_id, attempt.date]
    end

    def week_key(attempt)
      [attempt.customer_id, attempt.date.cwyear, attempt.date.cweek]
    end
  end
end
