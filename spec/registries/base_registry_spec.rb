# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FundLoad::Registries::BaseRegistry do
  subject(:registry) { described_class.new }

  let(:attempt) { instance_double('Attempt') }

  describe '#can_accept?' do
    it 'raises NotImplementedError' do
      expect { registry.can_accept?(attempt) }.to raise_error(NotImplementedError)
    end
  end

  describe '#record!' do
    it 'raises NotImplementedError' do
      expect { registry.record!(attempt) }.to raise_error(NotImplementedError)
    end
  end
end
