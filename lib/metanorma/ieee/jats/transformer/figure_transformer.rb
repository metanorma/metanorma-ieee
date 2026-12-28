# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds Niso::Jats::Fig from FigureBlock nodes.
        class FigureTransformer < Base
          def transform(figure_block)
            ModelBuilder.fig(
              id: figure_block.id,
              label: label_for(figure_block),
              caption: caption_for(figure_block),
              graphic: graphic_for(figure_block),
            )
          end

          private

          def label_for(figure_block)
            text = RenderedTextExtractor.text_of(figure_block.fmt_name)
            text.empty? ? nil : text
          end

          def caption_for(figure_block)
            text = RenderedTextExtractor.text_of(figure_block.name)
            text.empty? ? nil : text
          end

          def graphic_for(figure_block)
            image = figure_block.image
            return nil unless image

            ModelBuilder.graphic(href: image.source)
          end
        end
      end
    end
  end
end
