# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::PrimeIdRegistry do
  subject(:registry) { described_class.new }

  describe '#blocked?' do
    it 'blocks prime attempts whose amount exceeds the threshold' do
      attempt = FundLoad::LoadAttempt.new(
        id: '2',
        customer_id: '1',
        load_amount: '$10000.00',
        time: '2000-01-04T00:00:00Z'
      )

      expect(registry).to be_blocked(attempt)
    end

    it 'blocks the second prime load on the same day' do
      first = build_attempt(id: 2, amount: 100, timestamp: '2000-01-04T00:00:00Z')
      second = build_attempt(id: 3, amount: 100, timestamp: '2000-01-04T01:00:00Z')

      expect(registry).not_to be_blocked(first)
      registry.record!(first)

      expect(registry).to be_blocked(second)
    end
  end
end
