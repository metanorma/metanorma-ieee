# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # IEEE STS terminology: a <terms> section becomes a <sec> holding
        # its introductory blocks and a <term-sec> of <term-display>
        # entries (term + def). The shared engine emits TBX termEntry
        # markup, which the IEEE-2.0 content model does not carry.
        class TermsTransformer < Base
          def transform(terms_section)
            ::Sts::NisoSts::Section.new do |sec|
              sec.id = terms_id(terms_section)
              append_label(sec, terms_section)
              append_title(sec, terms_section)
              append_content(sec, terms_section)
              term_sec = build_term_sec(terms_section)
              sec.term_sec term_sec if term_sec
            end
          end

          # A term entry carried directly on a clause becomes a single
          # <term-sec> block.
          def transform_term(term)
            display = build_term_display(term)
            return nil unless display

            ::Sts::NisoSts::TermSection.new do |ts|
              ts.term_display display
            end
          end

          private

          def terms_id(terms_section)
            id_generator.id_for_terms(terms_section, autonum_of(terms_section))
          end

          def autonum_of(terms_section)
            autonum = Metanorma::Document::Sts::Transformer::
              RenderedTextExtractor.autonum_of(terms_section).to_s.strip
            autonum.empty? ? nil : autonum
          end

          def append_label(sec, terms_section)
            autonum = autonum_of(terms_section)
            return unless autonum

            sec.label ::Sts::NisoSts::Label.new(content: [autonum])
          end

          def append_title(sec, terms_section)
            title = title_text(terms_section)
            return unless title

            sec.title ::Sts::NisoSts::Title.new(content: [title])
          end

          def title_text(terms_section)
            return nil unless terms_section.title

            text = text_of(terms_section.title)
            text.empty? ? nil : text
          end

          def text_of(node)
            Metanorma::Document::Sts::Transformer::RenderedTextExtractor
              .text_of(node).to_s.strip
          end

          def append_content(sec, terms_section)
            attrs = Metanorma::Document::Sts::Transformer::BlockDispatcher::
              TYPED_ATTR_DISPATCH.keys + %i[clause]
            content = []
            Metanorma::Document::Sts::Transformer::SourceOrder.entries(
              terms_section, attrs
            ).each do |attr, item|
              next unless item.is_a?(Lutaml::Model::Serializable)

              append_block(content, attr, item)
            end
            section_transformer.append_section_content(sec, content)
          end

          def append_block(content, attr, item)
            if attr == :clause
              child = section_transformer.transform(item)
              content << child if child
            else
              dispatcher.dispatch_block(attr, item, content)
            end
          end

          def build_term_sec(terms_section)
            displays = Array(terms_section.terms).filter_map do |term|
              build_term_display(term)
            end
            return nil if displays.empty?

            ::Sts::NisoSts::TermSection.new do |ts|
              displays.each { |display| ts.term_display display }
            end
          end

          def build_term_display(term)
            text = preferred_text(term)
            return nil unless text

            ::Sts::NisoSts::TermDisplay.new do |display|
              display.term ::Sts::NisoSts::Term.new(text: [text])
              definition = build_definition(term)
              display.definition = definition if definition
            end
          end

          def preferred_text(term)
            designation = Array(term.preferred).first
            text = designation ? text_of(designation) : ""
            text = text_of(term) if text.empty?
            text.empty? ? nil : text
          end

          def build_definition(term)
            paragraphs = definition_paragraphs(term)
            return nil if paragraphs.empty?

            ::Sts::NisoSts::Def.new(paragraph: paragraphs)
          end

          def definition_paragraphs(term)
            Array(term.definition).flat_map do |definition|
              definition_source_paragraphs(definition).map do |para|
                paragraph_transformer.transform(para)
              end
            end
          end

          def definition_source_paragraphs(definition)
            verbal = definition.verbalexpression
            verbal_paragraphs = verbal ? Array(verbal.paragraph) : []
            verbal_paragraphs + Array(definition.p)
          end
        end
      end
    end
  end
end
