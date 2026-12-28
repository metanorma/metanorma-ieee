# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Adds the IEEE document model's TermsSection class to the
        # shared engine dispatch table: the engine maps "IsoTermsSection"
        # only, while the IEEE document model parses <terms> into
        # Metanorma::Standoc::Document::Sections::TermsSection.
        class BlockDispatcher <
          Metanorma::Document::Sts::Transformer::BlockDispatcher
          def model_class_dispatch
            @model_class_dispatch ||=
              super.merge("TermsSection" => :dispatch_via_terms)
          end

          def dispatch_via_terms(obj)
            terms_transformer.transform(obj)
          end

          def terms_transformer
            @terms_transformer ||= TermsTransformer.new(context)
          end
        end
      end
    end
  end
end
