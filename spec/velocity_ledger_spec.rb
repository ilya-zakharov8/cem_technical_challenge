# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::VelocityLedger do
  subject(:ledger) { described_class.new }

  describe '#can_accept?' do
    it 'rejects the fourth daily attempt even if previous were accepted' do
      %w[00 01 02].each do |hour|
        attempt = build_attempt(id: hour, amount: 5, timestamp: "2000-01-04T#{hour}:00:00Z")

        expect(ledger.can_accept?(attempt)).to eq(true)
        ledger.record!(attempt)
      end

      fourth = build_attempt(id: 99, amount: 5, timestamp: '2000-01-04T05:00:00Z')

      expect(ledger.can_accept?(fourth)).to eq(false)
    end

    it 'rejects a load once the weekly amount is exceeded' do
      %w[04 05 06 07].each do |day|
        attempt = build_attempt(id: day, amount: 5000, timestamp: "2000-01-#{day}T00:00:00Z")

        expect(ledger.can_accept?(attempt)).to eq(true)
        ledger.record!(attempt)
      end

      attempt = build_attempt(id: 8, amount: 5000, timestamp: '2000-01-08T00:00:00Z')

      expect(ledger.can_accept?(attempt)).to eq(false)
    end
  end
end
