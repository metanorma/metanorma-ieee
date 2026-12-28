# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      # IEEE STS v2.0 transformer tree: presentation XML → Sts::IeeeSts
      # models on the shared Metanorma::Document::Sts engine. The IEEE
      # profile registers these classes as structure hooks; the front
      # matter is built by IeeeMetaTransformer from bibdata, and the
      # body/back delegate content transformation to the engine.
      module Transformer
        autoload :SourceDocument, "#{__dir__}/transformer/source_document"
        autoload :Standard, "#{__dir__}/transformer/standard"
        autoload :Context, "#{__dir__}/transformer/context"
        autoload :ModelBuilder, "#{__dir__}/transformer/model_builder"
        autoload :Base, "#{__dir__}/transformer/base"
        autoload :DocumentCounts, "#{__dir__}/transformer/document_counts"
        autoload :BoilerplateClauses,
                 "#{__dir__}/transformer/boilerplate_clauses"
        autoload :BlockDispatcher,
                 "#{__dir__}/transformer/block_dispatcher"
        autoload :SectionTransformer,
                 "#{__dir__}/transformer/section_transformer"
        autoload :ReferenceTransformer,
                 "#{__dir__}/transformer/reference_transformer"
        autoload :FormulaTransformer,
                 "#{__dir__}/transformer/formula_transformer"
        autoload :TermsTransformer,
                 "#{__dir__}/transformer/terms_transformer"
        autoload :LegalNoticeTransformer,
                 "#{__dir__}/transformer/legal_notice_transformer"
        autoload :ParticipantsTransformer,
                 "#{__dir__}/transformer/participants_transformer"
        autoload :IntroductionTransformer,
                 "#{__dir__}/transformer/introduction_transformer"
        autoload :IeeeMetaTransformer,
                 "#{__dir__}/transformer/ieee_meta_transformer"
        autoload :FrontTransformer,
                 "#{__dir__}/transformer/front_transformer"
        autoload :BodyTransformer, "#{__dir__}/transformer/body_transformer"
        autoload :BackTransformer, "#{__dir__}/transformer/back_transformer"
        autoload :DocumentTransformer,
                 "#{__dir__}/transformer/document_transformer"
      end
    end
  end
end
