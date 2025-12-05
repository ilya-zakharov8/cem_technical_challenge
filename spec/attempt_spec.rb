# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::Attempt do
  describe '#monday?' do
    it 'returns true for attempts on Monday' do
      attempt = described_class.new(
        id: '1',
        customer_id: '2',
        amount: BigDecimal('10.00'),
        time: Time.parse('2000-01-03T10:00:00Z')
      )

      expect(attempt).to be_monday
    end
  end

  describe '#prime_id?' do
    it 'returns true for prime ids and false otherwise' do
      prime_attempt = described_class.new(
        id: '13',
        customer_id: '1',
        amount: BigDecimal('10.00'),
        time: Time.parse('2000-01-04T00:00:00Z')
      )

      composite_attempt = described_class.new(
        id: '15',
        customer_id: '1',
        amount: BigDecimal('10.00'),
        time: Time.parse('2000-01-04T00:00:00Z')
      )

      expect(prime_attempt).to be_prime_id
      expect(composite_attempt).not_to be_prime_id
    end
  end
end
