# frozen_string_literal: true

module IsoDoc
  module Ieee
    module Docx
      # The boilerplate's table of editions and ISBNs prints as lines, its
      # cells parted by tabs.
      module TabbedRows
        TABLE = Metanorma::Document::Components::Tables::TableBlock

        private

        def table_rows(table)
          [table.thead, table.tbody].compact
            .flat_map { |section| Array(section.tr) }
        end

        def write_row(row, builder)
          (Array(row.th) + Array(row.td)).each_with_index do |cell, index|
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
