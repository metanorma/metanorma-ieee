# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds a Niso::Jats::DefList for each typed term entry.
        # (IEEE's `std-def-list` element is not modelled by niso-jats;
        # the generic JATS def-list carries term and definition.)
        class TermTransformer < Base
          def transform(term)
            ModelBuilder.def_list(items: [def_item(term)])
          end

          private

          def def_item(term)
            ModelBuilder.def_item(
              term: term_text(term),
              paragraphs: definition_paragraphs(term),
            )
          end

          def term_text(term)
            preferred = Array(term.preferred).first
            return "" unless preferred

            RenderedTextExtractor.text_of(preferred)
          end

          def definition_paragraphs(term)
            text = definition_text(term)
            return [] if text.empty?

            [paragraph_transformer.transform_text(text)]
          end

          def definition_text(term)
            Array(term.definition).map do |definition|
              RenderedTextExtractor.text_of(definition)
            end.reject(&:empty?).join(" ")
          end
        end
      end
    end
  end
end
