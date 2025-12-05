# frozen_string_literal: true

module FundLoad
  # Evaluates whether an attempt should be accepted and records successful loads.
  class LoadAdjudicator
    def initialize(ledger: VelocityLedger.new, prime_registry: PrimeIdRegistry.new)
      @ledger = ledger
      @prime_registry = prime_registry
    end

    def process(attempt)
      effective_amount = @ledger.effective_amount_for(attempt)
      accepted = accept?(attempt, effective_amount)
      record_acceptance!(attempt, effective_amount) if accepted
      build_result(attempt, accepted)
    end

    private

    def accept?(attempt, effective_amount)
      return false if @prime_registry.blocked?(attempt)

      @ledger.can_accept?(attempt, effective_amount)
    end

    def record_acceptance!(attempt, effective_amount)
      @ledger.record!(attempt, effective_amount)
      @prime_registry.record!(attempt)
    end

    def build_result(attempt, accepted)
      { id: attempt.id, customer_id: attempt.customer_id, accepted: accepted }
    end
  end
end
