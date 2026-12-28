# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # IEEE <disp-formula>: a formula's "where" paragraph and symbol
        # definition list (the <key>/<dl> children) travel in a <legend>
        # attached to the disp-formula rather than as sibling blocks.
        class FormulaTransformer <
          Metanorma::Document::Sts::Transformer::FormulaTransformer
          def transform(source_formula)
            formula = super
            return formula unless formula

            legend = build_legend(source_formula)
            formula.legend legend if legend
            formula
          end

          private

          def build_legend(source_formula)
            paragraphs = formula_paragraphs(source_formula)
            def_lists = formula_def_lists(source_formula)
            return nil if paragraphs.empty? && def_lists.empty?

            legend_model(paragraphs, def_lists)
          end

          def legend_model(paragraphs, def_lists)
            ::Sts::NisoSts::Legend.new do |legend|
              paragraphs.each do |para|
                legend.p paragraph_transformer.transform(para)
              end
              def_lists.each do |def_list|
                legend.def_list dl_transformer.transform(def_list)
              end
            end
          end

          def formula_paragraphs(source_formula)
            Array(source_formula.p) + Array(source_formula.key&.p)
          end

          def formula_def_lists(source_formula)
            [source_formula.dl, source_formula.key&.dl].compact
          end
        end
      end
    end
  end
end
