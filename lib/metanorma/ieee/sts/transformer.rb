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
