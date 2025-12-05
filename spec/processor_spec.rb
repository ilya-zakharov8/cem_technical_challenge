# frozen_string_literal: true

require 'spec_helper'
require 'stringio'
require 'json'

RSpec.describe FundLoad::Processor do
  describe '#run' do
    it 'streams results as JSON lines for each attempt' do
      input = StringIO.new(<<~JSON.lines.map(&:strip).join("\n"))
        {"id":"1","customer_id":"10","load_amount":"$100.00","time":"2000-01-04T00:00:00Z"}
        {"id":"2","customer_id":"10","load_amount":"$6000.00","time":"2000-01-04T01:00:00Z"}
      JSON
      output = StringIO.new

      described_class.new(input: input, output: output).run

      output.rewind
      lines = output.each_line.map { |line| JSON.parse(line, symbolize_names: true) }

      expect(lines).to eq(
        [
          { id: '1', customer_id: '10', accepted: true },
          { id: '2', customer_id: '10', accepted: false }
        ]
      )
    end

    it 'skips blank lines without attempting to parse them' do
      input = StringIO.new(<<~JSON.lines.map(&:rstrip).join("\n"))
        {"id":"1","customer_id":"10","load_amount":"$50.00","time":"2000-01-04T00:00:00Z"}


        {"id":"2","customer_id":"10","load_amount":"$50.00","time":"2000-01-05T00:00:00Z"}
      JSON
      output = StringIO.new

      described_class.new(input: input, output: output).run

      output.rewind
      lines = output.each_line.map { |line| JSON.parse(line, symbolize_names: true) }

      expect(lines.size).to eq(2)
      expect(lines.first[:id]).to eq('1')
      expect(lines.last[:id]).to eq('2')
    end
  end
end
