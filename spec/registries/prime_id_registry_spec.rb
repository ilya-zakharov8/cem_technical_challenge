# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::Registries::PrimeIdRegistry do
  subject(:registry) { described_class.new }

  describe '#blocked?' do
    it 'blocks prime attempts whose amount exceeds the threshold' do
      attempt = build_attempt(id: 2, amount: 10_000, timestamp: '2000-01-04T00:00:00Z')

      expect(registry).to be_blocked(attempt)
    end

    it 'blocks the second prime load on the same day' do
      first = build_attempt(id: 2, amount: 100, timestamp: '2000-01-04T00:00:00Z')
      second = build_attempt(id: 3, amount: 100, timestamp: '2000-01-04T01:00:00Z')

      expect(registry).not_to be_blocked(first)
      registry.record!(first)

      expect(registry).to be_blocked(second)
    end

    it 'ignores non-prime attempts entirely' do
      attempt = build_attempt(id: 4, amount: 100, timestamp: '2000-01-04T00:00:00Z')

      expect(registry).not_to be_blocked(attempt)
    end
  end

  describe '#record!' do
    it 'does not mark usage for non-prime attempts' do
      attempt = build_attempt(id: 4, amount: 100, timestamp: '2000-01-04T00:00:00Z')

      registry.record!(attempt)

      expect(registry).not_to be_blocked(attempt)
    end
  end
end
