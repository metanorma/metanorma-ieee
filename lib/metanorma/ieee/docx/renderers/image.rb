# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      module Renderers
        # Images no wider than the IEEE text column.
        class Image < Metanorma::Iso::Docx::Renderers::ImageRenderer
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
      end
    end
  end
end
