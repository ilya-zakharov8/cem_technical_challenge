# frozen_string_literal: true

require 'bigdecimal'

module FundLoad
  require_relative 'velocity_ledger/daily_activity'
  require_relative 'velocity_ledger/weekly_activity'

  # Maintains customer velocity information for daily/weekly limits.
  class VelocityLedger
    def initialize
      @daily_activity = DailyActivity.new
      @weekly_activity = WeeklyActivity.new
    end

    def can_accept?(attempt)
      @daily_activity.can_accept?(attempt) &&
        @weekly_activity.can_accept?(attempt)
    end

    def record!(attempt)
      @daily_activity.record!(attempt)
      @weekly_activity.record!(attempt)
    end
  end
end
