# frozen_string_literal: true

module FundLoad
  # Evaluates whether an attempt should be accepted and records successful loads.
  class LoadAdjudicator
    def initialize(ledger: VelocityLedger.new, prime_registry: PrimeIdRegistry.new)
      @ledger = ledger
      @prime_registry = prime_registry
    end

    def process(attempt)
      accepted = accept?(attempt)
      record_acceptance!(attempt) if accepted
      build_result(attempt, accepted)
    end

    private

    def accept?(attempt)
      return false if @prime_registry.blocked?(attempt)

      @ledger.can_accept?(attempt)
    end

    def record_acceptance!(attempt)
      @ledger.record!(attempt)
      @prime_registry.record!(attempt)
    end

    def build_result(attempt, accepted)
      { id: attempt.id, customer_id: attempt.customer_id, accepted: accepted }
    end
  end
end
