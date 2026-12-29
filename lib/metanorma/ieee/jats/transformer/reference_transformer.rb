# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds Niso::Jats::RefList from a references section's
        # Relaton bibitem entries.
        class ReferenceTransformer < Base
          def transform_list(section)
            refs = Array(section.references).map { |item| transform_ref(item) }
            ModelBuilder.ref_list(refs: refs)
          end

          def transform_ref(item)
            ModelBuilder.ref(id: item.id, mixed_citation: citation_text(item))
          end

          private

          def citation_text(item)
            candidates = [
              RenderedTextExtractor.text_of(item.formattedref),
              RenderedTextExtractor.text_of(item.title),
              identifiers_text(item),
            ]
            candidates.find { |text| !text.to_s.empty? }.to_s
          end

          def identifiers_text(item)
            Array(item.docidentifier).map { |id| id.content.to_s }.join(" ")
          end
        end
      end
    end
  end
end
