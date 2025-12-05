# frozen_string_literal: true

require 'json'

module FundLoad
  # Streams the input and writes adjudication results as JSON lines.
  class Processor
    def initialize(input:, output:, velocity_ledger: VelocityLedger.new)
      @input = input
      @output = output
      @velocity_ledger = velocity_ledger
    end

    def run
      each_attempt do |attempt|
        result = @velocity_ledger.process(attempt)

        write_result(result)
      end
    end

    private

    def each_attempt
      @input.each_line do |line|
        line = line.strip
        next if line.empty?

        yield LoadAttempt.from_json(line)
      end
    end

    def write_result(result)
      @output.puts(JSON.generate(result))
    end
  end
end
