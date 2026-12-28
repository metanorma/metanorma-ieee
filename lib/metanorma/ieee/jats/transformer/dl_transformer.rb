# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds Niso::Jats::DefList from DefinitionList nodes.
        class DlTransformer < Base
          def transform(source_dl)
            dd_elements = Array(source_dl.dd)
            dt_elements = Array(source_dl.dt)
            items = dt_elements.each_with_index.filter_map do |dt, index|
              build_item(dt, dd_elements[index])
            end
            ModelBuilder.def_list(items: items)
          end

          private

          def build_item(term_element, dd_element)
            term = RenderedTextExtractor.text_of(term_element)
            paragraphs = dd_paragraphs(dd_element)
            return nil if term.empty? && paragraphs.empty?

            ModelBuilder.def_item(term: term, paragraphs: paragraphs)
          end

          def dd_paragraphs(dd_element)
            return [] unless dd_element

            paragraphs = Array(dd_element.p)
            if paragraphs.any?
              paragraphs.map { |para| paragraph_transformer.transform(para) }
            else
              fallback_paragraph(dd_element)
            end
          end

          def fallback_paragraph(dd_element)
            text = RenderedTextExtractor.text_of(dd_element)
            text.empty? ? [] : [paragraph_transformer.transform_text(text)]
          end
        end
      end
    end
  end
end
