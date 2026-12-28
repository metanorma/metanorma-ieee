# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      # Per-element transformer steps. Each step walks the typed
      # Metanorma::Ieee::Document model and emits Niso::Jats models.
      module Transformer
        autoload :Base, "metanorma/ieee/jats/transformer/base"
        autoload :BlockDispatcher,
                 "metanorma/ieee/jats/transformer/block_dispatcher"
        autoload :BodyTransformer,
                 "metanorma/ieee/jats/transformer/body_transformer"
        autoload :BackTransformer,
                 "metanorma/ieee/jats/transformer/back_transformer"
        autoload :DocumentTransformer,
                 "metanorma/ieee/jats/transformer/document_transformer"
        autoload :FrontTransformer,
                 "metanorma/ieee/jats/transformer/front_transformer"
        autoload :StdMetaTransformer,
                 "metanorma/ieee/jats/transformer/std_meta_transformer"
        autoload :ContribGroupTransformer,
                 "metanorma/ieee/jats/transformer/contrib_group_transformer"
        autoload :SectionTransformer,
                 "metanorma/ieee/jats/transformer/section_transformer"
        autoload :ParagraphTransformer,
                 "metanorma/ieee/jats/transformer/paragraph_transformer"
        autoload :InlineTransformer,
                 "metanorma/ieee/jats/transformer/inline_transformer"
        autoload :ListTransformer,
                 "metanorma/ieee/jats/transformer/list_transformer"
        autoload :DlTransformer,
                 "metanorma/ieee/jats/transformer/dl_transformer"
        autoload :TermTransformer,
                 "metanorma/ieee/jats/transformer/term_transformer"
        autoload :TableTransformer,
                 "metanorma/ieee/jats/transformer/table_transformer"
        autoload :FigureTransformer,
                 "metanorma/ieee/jats/transformer/figure_transformer"
        autoload :FormulaTransformer,
                 "metanorma/ieee/jats/transformer/formula_transformer"
        autoload :NoteTransformer,
                 "metanorma/ieee/jats/transformer/note_transformer"
        autoload :ReferenceTransformer,
                 "metanorma/ieee/jats/transformer/reference_transformer"
        autoload :DocumentCounter,
                 "metanorma/ieee/jats/transformer/document_counter"
        autoload :RenderedTextExtractor,
                 "metanorma/ieee/jats/transformer/rendered_text_extractor"
      end
    end
  end
end
