# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::Registries::PrimeIdRegistry do
  subject(:registry) { described_class.new }

  describe '#can_accept?' do
    it 'rejects prime attempts whose amount exceeds the threshold' do
      attempt = build_attempt(id: 2, amount: 10_000, timestamp: '2000-01-04T00:00:00Z')

      expect(registry.can_accept?(attempt)).to be(false)
    end

    it 'rejects the second prime load on the same day' do
      first = build_attempt(id: 2, amount: 100, timestamp: '2000-01-04T00:00:00Z')
      second = build_attempt(id: 3, amount: 100, timestamp: '2000-01-04T01:00:00Z')

      expect(registry.can_accept?(first)).to be(true)
      registry.record!(first)

      expect(registry.can_accept?(second)).to be(false)
    end

    it 'allows non-prime attempts' do
      attempt = build_attempt(id: 4, amount: 100, timestamp: '2000-01-04T00:00:00Z')

      expect(registry.can_accept?(attempt)).to be(true)
    end
  end

  describe '#blocked?' do
    it 'returns the opposite response to can_accept?' do
      attempt = build_attempt(id: 5, amount: 100, timestamp: '2000-01-04T00:00:00Z')

      expect(registry.blocked?(attempt)).to eq(!registry.can_accept?(attempt))
    end
  end

  describe '#record!' do
    it 'does not mark usage for non-prime attempts' do
      attempt = build_attempt(id: 4, amount: 100, timestamp: '2000-01-04T00:00:00Z')

      registry.record!(attempt)

      expect(registry.can_accept?(attempt)).to be(true)
    end
  end
end
