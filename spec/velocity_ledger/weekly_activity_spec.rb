# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::VelocityLedger::WeeklyActivity do
  subject(:activity) { described_class.new(limit: limit) }

  let(:limit) { BigDecimal('50') }

  describe '#can_accept?' do
    it 'rejects attempts that would exceed the weekly total' do
      recorded_attempt = build_attempt(id: 1, amount: 45, timestamp: '2000-01-04T00:00:00Z')
      activity.record!(recorded_attempt)
      exceeding_attempt = build_attempt(id: 2, amount: 6, timestamp: '2000-01-05T00:00:00Z')

      expect(activity.can_accept?(exceeding_attempt)).to eq(false)
    end

    it 'tracks weekly totals per-customer and per-week' do
      first_week = build_attempt(id: 1, amount: 40, timestamp: '2000-01-04T00:00:00Z')
      following_week = build_attempt(id: 2, amount: 20, timestamp: '2000-01-11T00:00:00Z')

      activity.record!(first_week)

      expect(activity.can_accept?(following_week)).to eq(true)
    end
  end
end
