# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::VelocityLedger do
  subject(:ledger) do
    described_class.new(
      daily_limit: daily_limit,
      weekly_limit: weekly_limit,
      daily_count_limit: daily_count_limit,
      monday_multiplier: monday_multiplier
    )
  end

  let(:daily_limit) { BigDecimal('30') }
  let(:weekly_limit) { BigDecimal('100') }
  let(:daily_count_limit) { 3 }
  let(:monday_multiplier) { 2 }

  describe '#effective_amount_for' do
    it 'doubles the amount for Monday attempts' do
      monday_attempt = build_attempt(id: 1, amount: 100, timestamp: '2000-01-03T00:00:00Z')

      expect(ledger.effective_amount_for(monday_attempt)).to eq(BigDecimal('200'))
    end
  end

  describe '#can_accept?' do
    it 'rejects the fourth daily attempt even if previous were accepted' do
      %w[00 01 02].each do |hour|
        attempt = build_attempt(id: hour, amount: 5, timestamp: "2000-01-04T#{hour}:00:00Z")
        effective = ledger.effective_amount_for(attempt)

        expect(ledger.can_accept?(attempt, effective)).to eq(true)
        ledger.record!(attempt, effective)
      end

      fourth = build_attempt(id: 99, amount: 5, timestamp: '2000-01-04T05:00:00Z')
      effective = ledger.effective_amount_for(fourth)

      expect(ledger.can_accept?(fourth, effective)).to eq(false)
    end

    it 'rejects a load once the weekly amount is exceeded' do
      %w[04 05 06].each do |day|
        attempt = build_attempt(id: day, amount: 30, timestamp: "2000-01-#{day}T00:00:00Z")
        effective = ledger.effective_amount_for(attempt)

        expect(ledger.can_accept?(attempt, effective)).to eq(true)
        ledger.record!(attempt, effective)
      end

      attempt = build_attempt(id: 8, amount: 20, timestamp: '2000-01-08T00:00:00Z')
      effective = ledger.effective_amount_for(attempt)

      expect(ledger.can_accept?(attempt, effective)).to eq(false)
    end
  end
end
