# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      module Renderers
        # IEEE sets the "where" list of a formula as tabbed paragraphs, and
        # other definition lists as a table with a narrow term column.
        class DefinitionList <
            Metanorma::Iso::Docx::Renderers::DefinitionListRenderer
          # The share of the text width given to the term column.
          TERM_SHARE = 0.25

          private

          def render_formula_key(list, doc)
            definitions = Array(list.dd)
            Array(list.dt).each_with_index do |term, index|
              formula_key_line(term, definitions[index], doc)
            end
          end

          def formula_key_line(term, definition, doc)
            para = term_line(term)
            return doc << para unless definition

            if block_definition?(definition)
              doc << para
              render_definition_blocks(definition, doc, :formula_description)
            else
              append_definition(definition, para)
              doc << para
            end
          end

          # The term and the tab before its meaning.
          def term_line(term)
            para = render_cell_paragraph(term, :formula_description)
            para << Uniword::Wordprocessingml::Run
              .new(tab: Uniword::Wordprocessingml::Tab.new)
            para
          end

          def append_definition(definition, para)
            formula_cell_content(definition).each do |part|
              @inline_renderer.render(part, para)
              anchor_entry(part, para)
            end
            anchor_paragraph(definition, para)
          end

          def render_general(list, doc)
            render_symbol_table(list, doc)
          end

          def render_symbol_table(list, doc)
            table = Uniword::Builder::TableBuilder.new
            definitions = Array(list.dd)
            Array(list.dt).each_with_index do |term, index|
              symbol_row(table, term, definitions[index])
            end
            set_columns(table.model)
            doc << table
          end

          def symbol_row(table, term, definition)
            table.row do |row|
              row.cell do |cell|
                cell << render_cell_paragraph(term, :table_body)
              end
              row.cell { |cell| symbol_definition_cell(definition, cell) }
            end
          end

          def set_columns(table)
            total = @context.text_width
            term = (total * TERM_SHARE).round
            widths = [term, total - term]
            table.grid = Uniword::Wordprocessingml::TableGrid.new(
              columns: widths.map do |width|
                Uniword::Wordprocessingml::GridCol.new(width: width)
              end,
            )
            table.rows.each { |row| set_cell_widths(row, widths) }
          end

          def set_cell_widths(row, widths)
            row.cells.zip(widths).each do |cell, width|
              cell.properties ||=
                Uniword::Wordprocessingml::TableCellProperties.new
              cell.properties.cell_width =
                Uniword::Properties::CellWidth.new(w: width, type: "dxa")
            end
          end
        end
      end
    end
  end
end
