# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      module Renderers
        # IEEE bullets: list l11, its levels by nesting depth.
        class UnorderedList < Metanorma::Iso::Docx::Renderers::UnorderedListRenderer
          private

          def render_item(item, doc, num_id, style_id)
            para = Uniword::Builder::ParagraphBuilder.new
            para.style = style_id if style_id
            para.numbering(num_id, style_level - 1) if num_id
            render_item_content(item, doc, para)
          end
        end
      end
    end
  end
end
