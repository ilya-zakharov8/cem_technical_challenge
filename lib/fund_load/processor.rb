# frozen_string_literal: true

require 'json'

module FundLoad
  # Streams the input and writes adjudication results as JSON lines.
  class Processor
    def initialize(input:, output:, rules_engine: RulesEngine.new)
      @input = input
      @output = output
      @rules_engine = rules_engine
    end

    def run
      @input.each_line do |line|
        line = line.strip
        next if line.empty?

        attempt = LoadAttempt.from_json(line)
        accepted = @rules_engine.accept?(attempt)
        @output.puts(JSON.generate({ id: attempt.id, customer_id: attempt.customer_id, accepted: accepted }))
      end
    end
  end
end
