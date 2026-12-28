# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds Niso::Jats::Sec models from the typed section models.
        class SectionTransformer < Base
          METADATA_CLASSES = %w[
            TitleWithAnnotationElement FmtTitleElement FmtXrefLabelElement
            VariantTitleElement FmtAnnotationStartElement
            FmtAnnotationEndElement FmtNameElement NameWithIdElement
            FmtFootnoteContainerElement LocalizedString LocalizedStrings
            FmtVal
          ].freeze

          SECTION_CLASSES = %w[
            ClauseSection AnnexSection TermsSection ContentSection
            DefinitionSection
          ].freeze

          def transform(source_section)
            ModelBuilder.section(
              id: section_id(source_section),
              label: label_for(source_section),
              title: title_for(source_section),
              content: content_of(source_section),
            )
          end

          def content_of(source_section)
            if references?(source_section)
              return references_content(source_section)
            end

            content = []
            source_section.each_mixed_content do |node|
              item = mixed_content_item(node)
              content.concat(Array(item).compact) if item
            end
            content
          end

          def mixed_content_item(node)
            return nil unless node.is_a?(Lutaml::Model::Serializable)
            return nil if metadata_node?(node)

            node_item(node)
          end

          def section_id(source_section)
            attrs = source_section.class.attributes
            semx = attrs.key?(:semx_id) ? source_section.semx_id : nil
            plain = attrs.key?(:id) ? source_section.id : nil
            presence(semx) || presence(plain)
          end

          def title_for(source_section)
            return nil unless source_section.class.attributes.key?(:title)

            presence(RenderedTextExtractor.text_of(source_section.title))
          end

          def label_for(source_section)
            return nil unless source_section.class.attributes.key?(:fmt_title)

            RenderedTextExtractor.caption_label(source_section.fmt_title)
          end

          def annex_label(annex)
            attrs = annex.class.attributes
            number = annex.autonum if attrs.key?(:autonum)
            number = annex.number if number.to_s.empty? && attrs.key?(:number)
            text = presence(number)
            text ? "Annex\u00A0#{text}" : nil
          end

          private

          def references?(source_section)
            source_section.class.name.split("::").last ==
              "StandardReferencesSection"
          end

          def references_content(section)
            content = section_blocks(section)
            if refs?(section)
              content << reference_transformer.transform_list(section)
            end
            content.concat(child_sections(section))
          end

          def refs?(section)
            Array(section.references).any?
          end

          def child_sections(section)
            Array(section.clauses).map { |c| transform(c) } +
              Array(section.subsections).map { |s| transform(s) }
          end

          def section_blocks(section)
            paragraphs(section) + lists(section) + tables(section) +
              notes(section)
          end

          def paragraphs(section)
            Array(section.p).map do |para|
              paragraph_transformer.transform(para)
            end
          end

          def lists(section)
            (Array(section.ol) + Array(section.ul)).map do |list|
              list_transformer.transform(list)
            end
          end

          def tables(section)
            Array(section.table).map do |table|
              table_transformer.transform(table)
            end
          end

          def notes(section)
            Array(section.note).map do |note|
              note_transformer.transform(note)
            end
          end

          def metadata_node?(node)
            METADATA_CLASSES.include?(node.class.name.split("::").last)
          end

          def node_item(node)
            name = node.class.name.split("::").last
            return transform(node) if SECTION_CLASSES.include?(name)
            return term_transformer.transform(node) if name == "Term"

            dispatcher.dispatch(node)
          end

          def presence(value)
            return nil if value.nil?
            return nil if value.to_s.strip.empty?

            value.to_s
          end
        end
      end
    end
  end
end
