# frozen_string_literal: true

require "metanorma/ieee/sts/profile"

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Shared conversion state, defaulting to the IEEE profile so the
        # engine's structure hooks resolve the IEEE subclasses.
        class Context < Metanorma::Document::Sts::Transformer::Context
          def initialize(source, presentation_xml: nil,
                         profile: Metanorma::Ieee::Sts::Profile.instance)
            super
          end
        end
      end
    end
  end
end
