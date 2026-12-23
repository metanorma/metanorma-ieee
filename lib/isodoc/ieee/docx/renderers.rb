# frozen_string_literal: true

module IsoDoc
  module Ieee
    module Docx
      # The ISO renderers IEEE changes.
      module Renderers
        # IEEE bullets: list l11, its levels by nesting depth.
        class UnorderedList < IsoDoc::Iso::Docx::Renderers::UnorderedListRenderer
          private

          def render_item(item, doc, num_id, style_id)
            para = Uniword::Builder::ParagraphBuilder.new
            para.style = style_id if style_id
            para.numbering(num_id, style_level - 1) if num_id
            render_item_content(item, doc, para)
          end
        end

        # The header rows of a table repeat on each page it runs to.
        class Table < IsoDoc::Iso::Docx::Renderers::TableRenderer
          private

          def render_table_row(table_row, tbl, row_type, spans)
            super
            return unless row_type == :header

            row = tbl.model.rows.last
            row.properties ||= Uniword::Wordprocessingml::TableRowProperties.new
            row.properties.tbl_header =
              Uniword::Wordprocessingml::TableRowProperties
                .coerce_table_header(true)
          end
        end

        # Images no wider than the IEEE text column.
        class Image < IsoDoc::Iso::Docx::Renderers::ImageRenderer
          EMU_PER_TWIP = 635

          private

          def resolved_image_dimensions(path, src_width, src_height)
            width, height = super
            limit = @context.text_width.to_i * EMU_PER_TWIP
            unless width && limit.positive? && width > limit
              return [width,
                      height]
            end

            [limit, height && (height * limit.to_f / width).round]
          end
        end

        # The table of contents, refreshed from the IEEE heading styles,
        # and listing the acknowledgements.
        class Toc < IsoDoc::Iso::Docx::TocBuilder
          STYLE_NAMES = {
            standard: "IEEEStds Level 1 Header,1,IEEEStds Level 2 Header,2," \
                      "IEEEStds Annex,1," \
                      "IEEEStds Level 1 (front matter),1",
            whitepaper: "IEEESectionHeader,1,heading 2,2,heading 3,3," \
                        "IEEEStds Annex,1,Unnumberedheading,1",
          }.freeze

          def initialize(resolver, inline_renderer, context, layout:)
            super(resolver, inline_renderer, context)
            @layout = layout
          end

          # Gives the preface headings their ToC bookmarks, although they
          # are rendered before the table of contents.
          def register(model)
            collect_entries(model)
          end

          private

          def add_preface_entries(entries, preface)
            super
            return unless preface.class.attributes.key?(:acknowledgements) &&
              preface.acknowledgements

            entries << build_entry(preface.acknowledgements, 1)
          end

          def instr_text_run(text)
            return super unless text == TOC_FIELD_INSTRUCTION

            super(" TOC \\h \\z \\t \"#{STYLE_NAMES.fetch(@layout.name)}\" ")
          end
        end
      end
    end
  end
end
