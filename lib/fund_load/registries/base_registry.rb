# frozen_string_literal: true

module FundLoad
  module Registries
    # Provides required interface for all registries.
    class BaseRegistry
      def can_accept?(_attempt)
        raise NotImplementedError, "#{self.class} must implement #can_accept?"
      end

      def record!(_attempt)
        raise NotImplementedError, "#{self.class} must implement #record!"
      end
    end
  end
end
