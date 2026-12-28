# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Adapter for the metanorma-core +document_transformers+
        # contract: +.new(model, options)+ where +model+ is the
        # Metanorma::Ieee::Document::Root parse result; +#transform+
        # returns the adapter and +#to_xml+ runs the full IEEE STS
        # pipeline.
        class Standard < Metanorma::Document::Sts::Transformer::Standard
          def profile
            Metanorma::Ieee::Sts::Profile.instance
          end
        end
      end
    end
  end
end
