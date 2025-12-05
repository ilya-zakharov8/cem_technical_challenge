# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::VelocityLedger do
  subject(:ledger) { described_class.new }

  def result_for(attempt)
    ledger.process(attempt)
  end

  def accepted?(attempt)
    result_for(attempt)[:accepted]
  end

  describe '#process' do
    it 'returns an adjudication result for accepted attempts' do
      attempt = build_attempt(id: 1, amount: 1000, timestamp: '2000-01-04T00:00:00Z')

      expect(result_for(attempt)).to eq(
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

    it 'rejects attempts once the weekly amount is exceeded' do
      %w[04 05 06 07].each do |day|
        attempt = build_attempt(id: day, amount: 5000, timestamp: "2000-01-#{day}T00:00:00Z")
        expect(accepted?(attempt)).to eq(true), "Expected day #{day} to be accepted"
      end

      attempt = build_attempt(id: 8, amount: 100, timestamp: '2000-01-08T00:00:00Z')

      expect(accepted?(attempt)).to eq(false)
    end

    it 'rejects Monday loads whose doubled amount exceeds the limit' do
      attempt = build_attempt(id: 1, amount: 3000, timestamp: '2000-01-03T00:00:00Z')

      expect(accepted?(attempt)).to eq(false)
    end

    it 'enforces prime id caps and single daily usage' do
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
