# frozen_string_literal: true

module IsoDoc
  module Ieee
    module Docx
      module Renderers
        # IEEE tables: the header rows repeat on each page, row headers are
        # bold in their own styles, and cells keep their alignment.
        class Table < IsoDoc::Iso::Docx::Renderers::TableRenderer
          include Caption

          # The alignments a cell changes its style's to.
          ALIGNED = %w[center right].freeze

          def render_table_name(table, doc)
            name = table.fmt_name || table.name
            return unless name

            para = Uniword::Builder::ParagraphBuilder.new
            para.style = @resolver.table_title_style
            with_bookmark(table, para) do
              caption(name, para, numbered: !table.unnumbered)
            end
            doc << para
          end

          private

          def render_table_row(table_row, tbl, row_type, spans)
            @row_headers = Array(table_row.th)
            super
            return unless row_type == :header

            row = tbl.model.rows.last
            row.properties ||= Uniword::Wordprocessingml::TableRowProperties.new
            row.properties.tbl_header =
              Uniword::Wordprocessingml::TableRowProperties
                .coerce_table_header(true)
          end

          def render_cell_content(cell, builder, row_type)
            return super if row_type == :header

            header = @row_headers.any? { |th| th.equal?(cell) }
            # A cell of a table nested in this one sets its own key.
            key = cell_key(cell, header)
            @cell_key = key
            super
            finish_cell(builder.model.paragraphs, cell.align, header, key)
          ensure
            @cell_key = nil
          end

          def table_cell_style_key(row_type)
            @cell_key || super
          end

          def cell_key(cell, header)
            centred = cell.align == "center"
            return centred ? :table_header : :table_head if header

            :table_center if centred
          end

          def finish_cell(paragraphs, align, header, key)
            finish_header(paragraphs, key) if header
            return unless ALIGNED.include?(align)

            paragraphs.each { |p| align_paragraph(p, align) }
          end

          # A left-aligned header's later lines are subheads.
          def finish_header(paragraphs, key)
            paragraphs.drop(1).each { |p| subhead(p) } if key == :table_head
            paragraphs.flat_map(&:runs).each { |run| embolden(run) }
          end

          def subhead(para)
            para.properties ||=
              Uniword::Wordprocessingml::ParagraphProperties.new
            para.properties.style = Uniword::Properties::StyleReference
              .new(value: @resolver.paragraph_style(:table_subhead))
          end

          def embolden(run)
            run.properties ||= Uniword::Wordprocessingml::RunProperties.new
            run.properties.bold = Uniword::Properties::Bold.new
          end

          def align_paragraph(para, align)
            para.properties ||=
              Uniword::Wordprocessingml::ParagraphProperties.new
            para.properties.alignment =
              Uniword::Properties::Alignment.new(value: align)
          end
        end
      end
    end
  end
end
