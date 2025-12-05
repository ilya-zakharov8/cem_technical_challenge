# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::LoadAttempt do
  describe '.from_json' do
    it 'parses the JSON line and normalizes attributes' do
      attempt = described_class.from_json(
        '{"id":"1","customer_id":"5","load_amount":"USD1,200.50","time":"2000-01-04T00:00:00Z"}'
      )

      expect(attempt.id).to eq('1')
      expect(attempt.customer_id).to eq('5')
      expect(attempt.amount).to eq(BigDecimal('1200.50'))
      expect(attempt.date).to eq(Date.new(2000, 1, 4))
    end
  end

  describe '#monday?' do
    it 'returns true for attempts on Monday' do
      attempt = described_class.new(
        id: '1',
        customer_id: '2',
        load_amount: '$10.00',
        time: '2000-01-03T10:00:00Z'
      )

      expect(attempt).to be_monday
    end
  end

  describe '#prime_id?' do
    it 'returns true for prime ids and false otherwise' do
      prime_attempt = described_class.new(
        id: '13',
        customer_id: '1',
        load_amount: '$10.00',
        time: '2000-01-04T00:00:00Z'
      )

      composite_attempt = described_class.new(
        id: '15',
        customer_id: '1',
        load_amount: '$10.00',
        time: '2000-01-04T00:00:00Z'
      )

      expect(prime_attempt).to be_prime_id
      expect(composite_attempt).not_to be_prime_id
    end
  end
end
