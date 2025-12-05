# frozen_string_literal: true

require_relative '../lib/fund_load_processor'

module AttemptFactory
  def build_attempt(id:, amount:, timestamp:, customer_id: '1')
    FundLoad::LoadAttempt.new(
      id: id.to_s,
      customer_id: customer_id.to_s,
      load_amount: format('$%.2f', amount),
      time: timestamp
    )
  end
end

RSpec.configure do |config|
  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  config.include AttemptFactory
end
