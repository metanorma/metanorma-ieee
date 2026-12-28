# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds the JATS `<body>` from the top-level clauses, terms
        # sections, definitions and references sections, in their
        # presentation `displayorder`.
        class BodyTransformer < Base
          PARAGRAPH_BLOCK =
            Metanorma::Document::Components::Paragraphs::ParagraphBlock

          def transform(source)
            sections = []
            paragraphs = []
            ordered_nodes(source).each do |node|
              append_node(node, sections, paragraphs)
            end
            ModelBuilder.body(sec: sections, paragraphs: paragraphs)
          end

          def append_node(node, sections, paragraphs)
            if node.is_a?(PARAGRAPH_BLOCK)
              append_paragraph(node, paragraphs)
            else
              sections.concat(Array(dispatcher.dispatch(node)).compact)
            end
          end

          def append_paragraph(node, paragraphs)
            return if title_paragraph?(node)

            paragraphs << paragraph_transformer.transform(node)
          end

          # Top-level section children in displayorder. The presentation
          # XML groups references last; displayorder restores the
          # printed clause order.
          def ordered_nodes(source)
            nodes = []
            index = 0
            source.sections&.each_mixed_content do |node|
              next unless node.is_a?(Lutaml::Model::Serializable)

              order = displayorder_of(node)
              nodes << [order, index, node]
              index += 1
            end
            nodes.sort_by { |order, idx, _| [order, idx] }.map(&:last)
          end

          private

          def displayorder_of(node)
            attrs = node.class.attributes
            return Float::INFINITY unless attrs.key?(:displayorder)

            node.displayorder || Float::INFINITY
          end

          def title_paragraph?(node)
            node.class_attr == "zzSTDTitle1"
          end
        end
      end
    end
  end
end
