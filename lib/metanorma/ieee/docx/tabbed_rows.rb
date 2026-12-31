# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      # The boilerplate's table of editions and ISBNs prints as lines, its
      # cells parted by tabs.
      module TabbedRows
        TABLE = Metanorma::Document::Components::Tables::TableBlock

        private

        def table_rows(table)
          [table.thead, table.tbody, table.tfoot].compact
            .flat_map { |section| Array(section.tr) }
        end

        # In document order: header and data cells may alternate.
        def cells(row)
          list = []
          each_ordered_element(row, allow_filter: %i[th td]) do |type, cell|
            list << cell if type == :element
          end
          list.empty? ? Array(row.th) + Array(row.td) : list
        end

        def write_row(row, builder)
          cells(row).each_with_index do |cell, index|
            if index.positive?
              builder << Uniword::Wordprocessingml::Run
                .new(tab: Uniword::Wordprocessingml::Tab.new)
            end
            @inline_renderer.render(cell, builder)
          end
        end
      end
    end
  end
end
