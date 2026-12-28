# frozen_string_literal: true

require "niso/jats"
require "metanorma/ieee/document"

module Metanorma
  module Ieee
    # IEEE presentation XML → IEEE JATS v1.7 (`standards-document`)
    # transformer. The pipeline is model-driven:
    #
    #   presentation XML → Metanorma::Ieee::Document::Root
    #                    → Niso::Jats::StandardsDocument → to_xml
    #
    # Nothing parses or rewrites XML strings.
    module Jats
      autoload :Context, "metanorma/ieee/jats/context"
      autoload :Converter, "metanorma/ieee/jats/converter"
      autoload :ModelBuilder, "metanorma/ieee/jats/model_builder"
      autoload :SourceDocument, "metanorma/ieee/jats/source_document"
      autoload :Transformer, "metanorma/ieee/jats/transformer"

      # Convert IEEE presentation XML (or a typed Ieee::Document::Root)
      # into an IEEE JATS v1.7 XML string.
      def self.convert(input)
        source = SourceDocument.parse(input)
        context = Context.new(source)
        Transformer::DocumentTransformer.new(context).transform_to_xml(source)
      end
    end
  end
end
