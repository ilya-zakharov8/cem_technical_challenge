# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::LoadAdjudicator do
  subject(:adjudicator) { described_class.new(ledger: ledger, prime_registry: prime_registry) }

  let(:ledger) { FundLoad::VelocityLedger.new }
  let(:prime_registry) { FundLoad::PrimeIdRegistry.new }

  def process_attempt(attempt)
    adjudicator.process(attempt)
  end

  def accepted?(attempt)
    process_attempt(attempt)[:accepted]
  end

  describe '#process' do
    it 'returns an adjudication result for accepted attempts' do
      attempt = build_attempt(id: 1, amount: 1000, timestamp: '2000-01-04T00:00:00Z')

      expect(process_attempt(attempt)).to eq(
        id: attempt.id,
        customer_id: attempt.customer_id,
        accepted: true
      )
    end

    it 'rejects the fourth attempt on the same day' do
      day = '2000-01-04'
      3.times do |index|
        attempt = build_attempt(id: index + 10, amount: 1000, timestamp: "#{day}T0#{index}:00:00Z")
        expect(accepted?(attempt)).to eq(true)
      end

      attempt = build_attempt(id: 99, amount: 1000, timestamp: "#{day}T05:00:00Z")

      expect(accepted?(attempt)).to eq(false)
    end

    it 'rejects attempts that exceed the daily amount limit' do
      first = build_attempt(id: 1, amount: 4000, timestamp: '2000-01-04T00:00:00Z')
      second = build_attempt(id: 2, amount: 1500, timestamp: '2000-01-04T01:00:00Z')

      expect(accepted?(first)).to eq(true)
      expect(accepted?(second)).to eq(false)
    end

    it 'rejects attempts that exceed the weekly limit' do
      %w[04 05 06 07].each do |day|
        attempt = build_attempt(id: day, amount: 5000, timestamp: "2000-01-#{day}T00:00:00Z")
        expect(accepted?(attempt)).to eq(true), "Expected day #{day} to be accepted"
      end

      attempt = build_attempt(id: 8, amount: 100, timestamp: '2000-01-08T00:00:00Z')

      expect(accepted?(attempt)).to eq(false)
    end

    it 'rejects Monday loads that exceed doubled velocity amount' do
      attempt = build_attempt(id: 1, amount: 3000, timestamp: '2000-01-03T00:00:00Z')

      expect(accepted?(attempt)).to eq(false)
    end

    it 'caps prime id amounts and enforces single daily usage' do
      large_prime = build_attempt(id: 2, amount: 10_000, timestamp: '2000-01-04T00:00:00Z')
      expect(accepted?(large_prime)).to eq(false)

      first = build_attempt(id: 3, amount: 100, timestamp: '2000-01-04T00:00:00Z')
      second = build_attempt(id: 5, amount: 100, timestamp: '2000-01-04T01:00:00Z')
      next_day = build_attempt(id: 7, amount: 100, timestamp: '2000-01-05T00:00:00Z')

      expect(accepted?(first)).to eq(true)
      expect(accepted?(second)).to eq(false)
      expect(accepted?(next_day)).to eq(true)
    end
  end
end
