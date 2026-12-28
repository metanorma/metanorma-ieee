# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Shared wiring for the IEEE transformer steps; collaborators are
        # resolved through the IEEE profile's structure-hook registry.
        class Base < Metanorma::Document::Sts::Transformer::Base
        end
      end
    end
  end
end
