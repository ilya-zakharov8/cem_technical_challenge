# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::LoadAttempt do
  describe '.from_json' do
    it 'parses the JSON line and returns an Attempt with normalized attributes' do
      attempt = described_class.from_json(
        '{"id":"1","customer_id":"5","load_amount":"USD1,200.50","time":"2000-01-04T00:00:00Z"}'
      )

      expect(attempt).to be_a(FundLoad::Attempt)
      expect(attempt.id).to eq('1')
      expect(attempt.customer_id).to eq('5')
      expect(attempt.amount).to eq(BigDecimal('1200.50'))
      expect(attempt.date).to eq(Date.new(2000, 1, 4))
    end
  end

  describe '.normalize_amount' do
    it 'strips currency symbols and commas prior to conversion' do
      normalized = described_class.normalize_amount('$USD1,234.56')

      expect(normalized).to eq('1234.56')
    end

    it 'raises an error when no digits remain after cleaning' do
      expect { described_class.normalize_amount('USD$') }.to raise_error(ArgumentError)
    end
  end
end
