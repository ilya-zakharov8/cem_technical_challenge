# frozen_string_literal: true

require 'bigdecimal'
require 'time'

require_relative '../lib/fund_load_processor'

module AttemptFactory
  def build_attempt(id:, amount:, timestamp:, customer_id: '1')
    FundLoad::Attempt.new(
      id: id.to_s,
      customer_id: customer_id.to_s,
      amount: BigDecimal(amount.to_s),
      time: Time.parse(timestamp)
    )
  end
end

RSpec.configure do |config|
  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  config.include AttemptFactory
end
