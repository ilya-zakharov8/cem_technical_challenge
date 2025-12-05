# frozen_string_literal: true

module FundLoad
  # Evaluates whether an attempt should be accepted and records successful loads.
  class LoadAdjudicator
    def initialize(ledger: VelocityLedger.new)
      @ledger = ledger
    end

    def process(attempt)
      @ledger.process(attempt)
    end
  end
end
