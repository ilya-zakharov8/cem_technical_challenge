# frozen_string_literal: true

require 'bigdecimal'

module FundLoad
  require_relative 'velocity_ledger/daily_activity'
  require_relative 'velocity_ledger/weekly_activity'

  # Maintains customer velocity information for daily/weekly limits.
  class VelocityLedger
    def initialize(prime_registry: PrimeIdRegistry.new)
      @daily_activity = DailyActivity.new
      @weekly_activity = WeeklyActivity.new
      @prime_registry = prime_registry
    end

    def process(attempt)
      accepted = accept?(attempt)
      record_acceptance!(attempt) if accepted

      { id: attempt.id, customer_id: attempt.customer_id, accepted: accepted }
    end

    private

    def accept?(attempt)
      return false if @prime_registry.blocked?(attempt)

      @daily_activity.can_accept?(attempt) &&
        @weekly_activity.can_accept?(attempt)
    end

    def record_acceptance!(attempt)
      @daily_activity.record!(attempt)
      @weekly_activity.record!(attempt)
      @prime_registry.record!(attempt)
    end
  end
end
