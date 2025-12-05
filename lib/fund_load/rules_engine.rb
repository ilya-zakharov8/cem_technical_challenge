# frozen_string_literal: true

module FundLoad
  # Applies velocity rules and sanctions to determine whether a load is accepted.
  class RulesEngine
    def initialize(ledger: VelocityLedger.new, prime_registry: PrimeIdRegistry.new)
      @ledger = ledger
      @prime_registry = prime_registry
    end

    def accept?(attempt)
      return false if @prime_registry.blocked?(attempt)

      effective_amount = @ledger.effective_amount_for(attempt)
      return false unless @ledger.can_accept?(attempt, effective_amount)

      @ledger.record!(attempt, effective_amount)
      @prime_registry.record!(attempt)
      true
    end
  end
end
