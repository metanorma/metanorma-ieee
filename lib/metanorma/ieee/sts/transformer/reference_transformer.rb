# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # IEEE reference sections. The reference renders normative
        # references as a <list list-content="normative-references"> of
        # list items whose paragraphs carry the citation (not as a
        # <ref-list>), and the annex bibliography as a <ref-list> whose
        # entries are labelled with the source ordinal ([B1], ...) and
        # cite the formatted reference.
        class ReferenceTransformer <
          Metanorma::Document::Sts::Transformer::ReferenceTransformer
          def transform_section(ref_section)
            return super unless normative_section?(ref_section)

            normative_section(ref_section)
          end

          # The annex bibliography as a NISO ref-list.
          def transform_annex_references(ref_section)
            ::Sts::NisoSts::ReferenceList.new do |list|
              Array(ref_section.references).each_with_index do |bibitem, i|
                ref = annex_ref(bibitem, i + 1)
                list.ref ref if ref
              end
            end
          end

          private

          def normative_section(ref_section)
            section = ::Sts::NisoSts::Section.new
            section.id = ref_section.id if ref_section.id
            append_normative_label(section, ref_section)
            append_normative_title(section, ref_section)
            Array(ref_section.p).each do |para|
              section.paragraphs paragraph_transformer.transform(para)
            end
            list = normative_reference_list(ref_section)
            section.list list if list
            section
          end

          def append_normative_label(section, ref_section)
            label = autonum(ref_section)
            section.label = ::Sts::NisoSts::Label.new(content: [label]) if label
          end

          def append_normative_title(section, ref_section)
            title = title_of(ref_section)
            return unless title

            section.title = ::Sts::NisoSts::Title.new(content: [title])
          end

          def normative_reference_list(ref_section)
            items = Array(ref_section.references).filter_map do |bibitem|
              normative_list_item(bibitem)
            end
            return nil if items.empty?

            ::Sts::NisoSts::List.new do |list|
              list.list_type = "simple"
              list.list_content = "normative-references"
              items.each { |item| list.list_item item }
            end
          end

          def normative_list_item(bibitem)
            citation = mixed_citation_for(bibitem)
            return nil unless citation

            paragraph = ::Sts::NisoSts::Paragraph.new
            paragraph.mixed_citation citation
            ::Sts::NisoSts::ListItem.new do |item|
              item.p paragraph
            end
          end

          def annex_ref(bibitem, ordinal)
            citation = mixed_citation_for(bibitem)
            return nil unless citation

            label = ordinal_label(bibitem) || "[#{ordinal}]"
            ::Sts::NisoSts::Reference.new do |ref|
              ref.id = bibitem.id if bibitem.id
              ref.label ::Sts::NisoSts::Label.new(content: [label])
              ref.mixed_citation citation
            end
          end

          def mixed_citation_for(bibitem)
            citation = ::Sts::NisoSts::MixedCitation.new
            citation.publication_format = "print"
            append_citation_entries(citation, formatted_entries(bibitem))
            if Array(citation.content).empty?
              text = citation_text(bibitem)
              citation.content text unless text.nil? || text.empty?
            end
            citation
          end

          def formatted_entries(bibitem)
            formatted = bibitem.formattedref
            return [] unless formatted

            paragraph_transformer.entries_for(formatted)
          end

          def append_citation_entries(citation, entries)
            entries.each do |kind, value|
              append_citation_entry(citation, kind, value)
            end
          end

          def append_citation_entry(citation, kind, value)
            if kind == :text
              citation.content value
              return
            end
            return unless citation.class.attributes.key?(kind)

            citation.public_send(kind, value)
          end

          def citation_text(bibitem)
            formatted = bibitem.formattedref
            text = formatted ? text_of(formatted) : ""
            text = identifier_text(bibitem) if text.empty?
            text.empty? ? nil : text
          end

          def identifier_text(bibitem)
            identifiers = Array(bibitem.docidentifier).reject do |ident|
              ident.type == "metanorma-ordinal"
            end
            return "" if identifiers.empty?

            (identifiers.first.content || identifiers.first).to_s.strip
          end

          def ordinal_label(bibitem)
            ident = Array(bibitem.docidentifier).find do |identifier|
              identifier.type == "metanorma-ordinal"
            end
            value = ordinal_value(ident)
            return value unless value.empty?

            biblio_tag_label(bibitem)
          end

          def ordinal_value(ident)
            ident ? (ident.content || ident).to_s.strip : ""
          end

          def biblio_tag_label(bibitem)
            return nil unless bibitem.biblio_tag

            tag = text_of(bibitem.biblio_tag)
            tag.empty? ? nil : tag
          end

          def autonum(ref_section)
            value = Metanorma::Document::Sts::Transformer::
              RenderedTextExtractor.autonum_of(ref_section).to_s.strip
            value.empty? ? nil : value
          end

          def title_of(ref_section)
            return nil unless ref_section.title

            text = text_of(ref_section.title)
            text.empty? ? nil : text
          end

          def text_of(node)
            Metanorma::Document::Sts::Transformer::RenderedTextExtractor
              .text_of(node).to_s.strip
          end
        end
      end
    end
  end
end
