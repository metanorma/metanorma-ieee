# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      module Renderers
        # IEEE figures: the caption follows the image, and precedes it in a
        # white paper.
        class Figure < Metanorma::Iso::Docx::Renderers::FigureRenderer
          include Caption

          def initialize(layout:, **)
            super(**)
            @layout = layout
            @depth = 0
          end

          def render(figure, doc)
            @depth += 1
            return super unless @layout.whitepaper?

            @context.with_figure do
              render_name_first(figure, doc)
              render_image(figure, doc)
              render_body(figure, doc)
            end
          ensure
            @depth -= 1
          end

          private

          def render_name_first(figure, doc)
            name = figure_name(figure) or return
            para = build_paragraph(@resolver.figure_title_style)
            with_bookmark(figure, para) do
              caption(name, para, numbered: numbered?(figure))
            end
            doc << para
          end

          def render_body(figure, doc)
            render_literal(figure, doc)
            render_sourcecode(figure, doc)
            render_subfigures(figure, doc)
            render_notes(figure, doc)
            render_key_list(figure, doc)
          end

          def render_name(figure, doc)
            render_name_first(figure, doc)
          end

          # Subfigures are lettered within their figure.
          def numbered?(figure)
            return false if @depth > 1

            !(figure.class.attributes.key?(:unnumbered) && figure.unnumbered)
          end
        end
      end
    end
  end
end
