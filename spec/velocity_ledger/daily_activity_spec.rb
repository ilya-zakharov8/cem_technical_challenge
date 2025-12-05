# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::VelocityLedger::DailyActivity do
  subject(:activity) { described_class.new(limit: limit, count_limit: count_limit) }

  let(:limit) { BigDecimal('15') }
  let(:count_limit) { 2 }
  let(:base_timestamp) { '2000-01-04T00:00:00Z' } # Tuesday to avoid Monday multiplier
  let(:large_attempt) { build_attempt(id: 1, amount: 10, timestamp: base_timestamp) }
  let(:small_attempt) { build_attempt(id: 2, amount: 1, timestamp: base_timestamp) }

  describe '#can_accept?' do
    it 'rejects once the amount limit would be exceeded' do
      activity.record!(large_attempt)
      exceeding_attempt = build_attempt(id: 3, amount: 6, timestamp: base_timestamp)

      expect(activity.can_accept?(exceeding_attempt)).to eq(false)
    end

    it 'rejects once the count limit is reached' do
      2.times { activity.record!(small_attempt) }
      another_attempt = build_attempt(id: 4, amount: 1, timestamp: base_timestamp)

      expect(activity.can_accept?(another_attempt)).to eq(false)
    end
  end

  describe '#record!' do
    it 'increments both amount and count totals for the customer day' do
      medium_attempt = build_attempt(id: 5, amount: 5, timestamp: base_timestamp)
      activity.record!(medium_attempt)

      exceeding_attempt = build_attempt(id: 6, amount: 11, timestamp: base_timestamp)
      acceptable_attempt = build_attempt(id: 7, amount: 10, timestamp: base_timestamp)

      expect(activity.can_accept?(exceeding_attempt)).to eq(false)
      expect(activity.can_accept?(acceptable_attempt)).to eq(true)
    end
  end
end
