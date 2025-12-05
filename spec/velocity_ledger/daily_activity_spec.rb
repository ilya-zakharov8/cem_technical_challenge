# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::VelocityLedger::DailyActivity do
  subject(:activity) { described_class.new(limit: limit, count_limit: count_limit) }

  let(:limit) { BigDecimal('15') }
  let(:count_limit) { 2 }
  let(:attempt) { build_attempt(id: 1, amount: 10, timestamp: '2000-01-03T00:00:00Z') }

  describe '#can_accept?' do
    it 'rejects once the amount limit would be exceeded' do
      activity.record!(attempt, BigDecimal('10'))

      expect(activity.can_accept?(attempt, BigDecimal('6'))).to eq(false)
    end

    it 'rejects once the count limit is reached' do
      2.times { activity.record!(attempt, BigDecimal('1')) }

      expect(activity.can_accept?(attempt, BigDecimal('1'))).to eq(false)
    end
  end

  describe '#record!' do
    it 'increments both amount and count totals for the customer day' do
      activity.record!(attempt, BigDecimal('5'))

      expect(activity.can_accept?(attempt, BigDecimal('11'))).to eq(false)
      expect(activity.can_accept?(attempt, BigDecimal('10'))).to eq(true)
    end
  end
end
