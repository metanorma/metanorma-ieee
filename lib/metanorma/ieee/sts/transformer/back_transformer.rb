# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Back content (annexes, bibliography). Delegates the content walk
        # to the shared engine and re-parses the result into the
        # Sts::IeeeSts element vocabulary.
        class BackTransformer <
          Metanorma::Document::Sts::Transformer::BackTransformer
        end
      end
    end
  end
end
