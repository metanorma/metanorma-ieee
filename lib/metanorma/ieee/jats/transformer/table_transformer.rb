# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds Niso::Jats::TableWrap from TableBlock nodes.
        class TableTransformer < Base
          def transform(table_block)
            ModelBuilder.table_wrap(
              id: table_block.id,
              label: label_for(table_block),
              caption: caption_for(table_block),
              table: build_table(table_block),
            )
          end

          private

          def build_table(table_block)
            thead = table_block.thead && build_head(table_block.thead)
            tbodies = table_block.tbody ? [build_body(table_block.tbody)] : []
            ModelBuilder.table(thead: thead, tbodies: tbodies)
          end

          def build_head(section)
            rows = Array(section.tr).map { |row| build_row(row) }
            ModelBuilder.thead(rows: rows)
          end

          def build_body(section)
            rows = Array(section.tr).map { |row| build_row(row) }
            ModelBuilder.tbody(rows: rows)
          end

          def build_row(row)
            header = Array(row.th).map { |cell| build_cell(cell, :th) }
            cells = Array(row.td).map { |cell| build_cell(cell, :td) }
            ModelBuilder.tr(cells: cells, header: header)
          end

          def build_cell(cell, tag)
            entries = inline_transformer.entries_for(cell)
            if entries.empty?
              entries = [[:text,
                          RenderedTextExtractor.text_of(cell)]]
            end
            ModelBuilder.public_send(tag) do |target|
              assign_span(target, :colspan, cell.colspan)
              assign_span(target, :rowspan, cell.rowspan)
              inline_transformer.apply(entries, target)
            end
          end

          def assign_span(target, attr, value)
            target.public_send(:"#{attr}=", value.to_s) if value
          end

          def label_for(table_block)
            return nil unless table_block.fmt_name

            text = RenderedTextExtractor.text_of(table_block.fmt_name)
            text.empty? ? nil : text
          end

          def caption_for(table_block)
            return nil unless table_block.name

            text = RenderedTextExtractor.text_of(table_block.name)
            text.empty? ? nil : text
          end
        end
      end
    end
  end
end
