# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Extracts plain rendered text from typed document model nodes.
        class RenderedTextExtractor
          SPAN_ELEMENT =
            Metanorma::Document::Components::Inline::SpanElement
          FALLBACK_ATTRS = %i[content text value].freeze

          def self.text_of(node)
            return "" if node.nil?
            return node if node.is_a?(String)

            extractor = new
            extractor.collect(node)
            extractor.text
          end

          # The paragraph texts of a Relaton abstract: its InlineContent
          # blocks, each stripped of markup and whitespace-normalised.
          def self.abstract_paragraphs(abstract)
            nodes = abstract.inline_content.nodes
            paragraphs = nodes.filter_map do |node|
              next unless node.is_a?(::Relaton::Bib::InlineContent::P)

              inline_text(node.inline_content.nodes).gsub(/\s+/, " ").strip
            end.reject(&:empty?)
            return paragraphs unless paragraphs.empty?

            text = inline_text(nodes).gsub(/\s+/, " ").strip
            text.empty? ? [] : [text]
          end

          def self.inline_text(node)
            case node
            when ::String then node
            when ::Array then node.map { |n| inline_text(n) }.join
            when ::Relaton::Bib::InlineContent::Br then " "
            when ::Relaton::Bib::InlineContent::Element
              inline_text(node.inline_content.nodes)
            else ""
            end
          end

          # Text of the `fmt-caption-label` span in a `fmt-title` (the
          # clause number, e.g. "1." or "1.1").
          def self.caption_label(fmt_title)
            return nil unless fmt_title

            span = find_caption_label(fmt_title)
            return nil unless span

            text = text_of(span).strip
            text.empty? ? nil : text
          end

          def self.find_caption_label(node)
            found = nil
            node.each_mixed_content do |child|
              next unless child.is_a?(SPAN_ELEMENT)
              next unless child.class_attr == "fmt-caption-label"

              found = child
              break
            end
            found
          end

          def initialize
            @parts = []
            @seen = {}.compare_by_identity
          end

          def text
            @parts.join.gsub(/\s+/, " ").strip
          end

          def collect(node)
            return if node.nil? || @seen.key?(node)

            @seen[node] = true
            collect_value(node)
          end

          private

          def collect_value(node)
            case node
            when String, Symbol, Numeric then @parts << node.to_s
            when Array then node.each { |item| collect(item) }
            when Lutaml::Model::Serializable then collect_model(node)
            end
          end

          def collect_model(model)
            before = @parts.length
            model.each_mixed_content { |child| collect(child) }
            return if @parts.length > before

            FALLBACK_ATTRS.each do |attr|
              return if collect_fallback_attribute?(model, attr)
            end
          end

          def collect_fallback_attribute?(model, attr)
            return false unless model.class.attributes.key?(attr)

            value = model.public_send(attr)
            return false if value.nil?

            before = @parts.length
            Array(value).each { |v| collect(v) }
            @parts.length > before
          end
        end
      end
    end
  end
end
