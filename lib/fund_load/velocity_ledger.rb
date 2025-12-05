# frozen_string_literal: true

require 'bigdecimal'

module FundLoad
  require_relative 'registries/daily_activity'
  require_relative 'registries/weekly_activity'

  # Maintains customer velocity information for daily/weekly limits.
  class VelocityLedger
    def initialize
      @registries = [
        Registries::PrimeIdRegistry.new,
        Registries::DailyActivity.new,
        Registries::WeeklyActivity.new
      ]
    end

    def process(attempt)
      accepted = accept?(attempt)
      record_acceptance!(attempt) if accepted

      { id: attempt.id, customer_id: attempt.customer_id, accepted: accepted }
    end

    private

    def accept?(attempt)
      @registries.all? do |registry|
        registry.can_accept?(attempt)
      end
    end

    def record_acceptance!(attempt)
      @registries.each do |registry|
        registry.record!(attempt)
      end
    end
  end
end
