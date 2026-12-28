# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Body content. The shared engine transformer walks the typed
        # document model and emits the NISO STS content tree; the IEEE
        # profile re-parses that content into the Sts::IeeeSts element
        # vocabulary (the ISOSTS-family content model is shared).
        class BodyTransformer <
          Metanorma::Document::Sts::Transformer::BodyTransformer
        end
      end
    end
  end
end
