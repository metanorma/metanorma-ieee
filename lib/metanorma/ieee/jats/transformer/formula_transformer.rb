# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds Niso::Jats::DispFormula from FormulaBlock nodes.
        class FormulaTransformer < Base
          def transform(formula_block)
            ModelBuilder.disp_formula(id: formula_block.anchor,
                                      content: [formula_text(formula_block)])
          end

          private

          def formula_text(formula_block)
            text = RenderedTextExtractor.text_of(formula_block.fmt_stem)
            return text unless text.empty?

            RenderedTextExtractor.text_of(formula_block.stem)
          end
        end
      end
    end
  end
end
