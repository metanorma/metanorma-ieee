# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      # Shared state for one conversion run: the typed source document
      # and the transformer factory.
      class Context
        attr_reader :source

        def initialize(source)
          @source = source
        end

        def build(step_class)
          step_class.new(self)
        end
      end
    end
  end
end
