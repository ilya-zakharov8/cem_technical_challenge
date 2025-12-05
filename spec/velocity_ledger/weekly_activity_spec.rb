# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::VelocityLedger::WeeklyActivity do
  subject(:activity) { described_class.new(limit: limit) }

  let(:limit) { BigDecimal('50') }

  describe '#can_accept?' do
    it 'rejects attempts that would exceed the weekly total' do
      attempt = build_attempt(id: 1, amount: 10, timestamp: '2000-01-03T00:00:00Z')
      activity.record!(attempt, BigDecimal('45'))

      expect(activity.can_accept?(attempt, BigDecimal('6'))).to eq(false)
    end

    it 'tracks weekly totals per-customer and per-week' do
      first_week = build_attempt(id: 1, amount: 10, timestamp: '2000-01-03T00:00:00Z')
      following_week = build_attempt(id: 2, amount: 10, timestamp: '2000-01-10T00:00:00Z')

      activity.record!(first_week, BigDecimal('40'))

      expect(activity.can_accept?(following_week, BigDecimal('20'))).to eq(true)
    end
  end
end
