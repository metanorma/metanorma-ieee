# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Shared wiring for transformer steps.
        class Base
          attr_reader :context

          def initialize(context)
            @context = context
          end

          def source
            context.source
          end

          def dispatcher
            @dispatcher ||= context.build(BlockDispatcher)
          end

          def inline_transformer
            @inline_transformer ||= context.build(InlineTransformer)
          end

          def paragraph_transformer
            @paragraph_transformer ||= context.build(ParagraphTransformer)
          end

          def section_transformer
            @section_transformer ||= context.build(SectionTransformer)
          end

          def list_transformer
            @list_transformer ||= context.build(ListTransformer)
          end

          def dl_transformer
            @dl_transformer ||= context.build(DlTransformer)
          end

          def term_transformer
            @term_transformer ||= context.build(TermTransformer)
          end

          def table_transformer
            @table_transformer ||= context.build(TableTransformer)
          end

          def figure_transformer
            @figure_transformer ||= context.build(FigureTransformer)
          end

          def formula_transformer
            @formula_transformer ||= context.build(FormulaTransformer)
          end

          def note_transformer
            @note_transformer ||= context.build(NoteTransformer)
          end

          def reference_transformer
            @reference_transformer ||= context.build(ReferenceTransformer)
          end
        end
      end
    end
  end
end
