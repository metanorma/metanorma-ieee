# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      module Renderers
        # Ordered lists labelled by Word numbering: each list is an instance
        # of IEEE's list l16, with its own start, number format and label.
        class OrderedList < Metanorma::Iso::Docx::Renderers::OrderedListRenderer
          LIST = 16
          FORMATS = { "alphabet" => "lowerLetter", "arabic" => "decimal",
                      "roman" => "lowerRoman",
                      "alphabet_upper" => "upperLetter",
                      "roman_upper" => "upperRoman" }.freeze

          def initialize(lists:, **)
            super(**)
            @lists = lists
          end

          def render(list, doc)
            style = @resolver.paragraph_style(:"list_number#{style_level}")
            level = list_level
            number = instance(list, level + 1)
            Array(list.listitem).each do |item|
              para = Uniword::Builder::ParagraphBuilder.new
              para.style = style if style
              para.numbering(number, level)
              render_item_content(item, doc, para)
            end
            render_attached_notes(list, doc)
          end

          private

          def instance(list, depth)
            format = FORMATS[list.type]
            @lists.add(LIST, depth: depth, start: (list.start || 1).to_i,
                             format: format,
                             text: format && label_text(list, depth))
          end

          # "%2)" from the delimiters Presentation XML prints around the
          # first item's number.
          def label_text(list, depth)
            name = Array(list.listitem).first&.fmt_name
            label = name ? collect_all_text(name).strip : ""
            before, after = label.match(/\A(\W*)\w+(\W*)\z/)&.captures
            "#{before}%#{depth}#{after || ')'}"
          end
        end
      end
    end
  end
end
