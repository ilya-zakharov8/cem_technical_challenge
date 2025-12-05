# frozen_string_literal: true

require 'bigdecimal'

module FundLoad
  require_relative 'registries/daily_activity'
  require_relative 'registries/weekly_activity'

  # Maintains customer velocity information for daily/weekly limits.
  class VelocityLedger
    def initialize
      @daily_activity = Registries::DailyActivity.new
      @weekly_activity = Registries::WeeklyActivity.new
      @prime_registry = Registries::PrimeIdRegistry.new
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
