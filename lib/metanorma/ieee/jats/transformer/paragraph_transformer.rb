# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds Niso::Jats::Paragraph models from ParagraphBlock nodes.
        class ParagraphTransformer < Base
          def transform(source_para)
            entries = inline_transformer.entries_for(source_para)
            ModelBuilder.paragraph do |para|
              inline_transformer.apply(entries, para)
            end
          end

          def transform_text(value)
            text = value.to_s
            ModelBuilder.paragraph do |para|
              para.content text unless text.empty?
            end
          end
        end
      end
    end
  end
end
