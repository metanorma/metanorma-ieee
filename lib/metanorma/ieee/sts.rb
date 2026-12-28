# frozen_string_literal: true

require "sts"
require "metanorma/document"
require "metanorma/ieee/document"

module Metanorma
  module Ieee
    # IEEE STS v2.0 toolkit for the IEEE flavor: converts Metanorma
    # presentation XML into IEEE Standards DTD with MathML 3.0 v2.0
    # (IEEE-2.0) XML through the shared Metanorma::Document::Sts engine
    # and the :ieee profile.
    module Sts
      autoload :Profile, "#{__dir__}/sts/profile"
      autoload :Transformer, "#{__dir__}/sts/transformer"

      PRESENTATION_TYPE_RE = /<metanorma\b[^>]*\btype="presentation"/

      class << self
        # Convert Metanorma presentation XML (or anything
        # SourceDocument.parse accepts) into IEEE STS v2.0 XML.
        #
        # @param input [String, Pathname, #read] the source XML.
        # @return [String] IEEE STS XML.
        def convert(input)
          xml_string = read_input(input)
          # Serialization is deterministic only under the leptris XML
          # adapter: the Nokogiri adapter normalizes U+00A0 and collapses
          # whitespace, which breaks reference parity. The scoped override
          # keeps the process-global adapter untouched.
          Lutaml::Model::Config.with_adapter(xml: :leptris) do
            transform_xml(xml_string)
          end
        end

        # Convert input to the typed Sts::IeeeSts::Standard model.
        #
        # @param input [String, Pathname, #read] the source XML.
        # @param presentation_xml [String, nil] the sibling presentation XML.
        # @return [Sts::IeeeSts::Standard]
        def convert_to_model(input, presentation_xml: nil)
          xml_string = read_input(input)
          source = Transformer::SourceDocument.parse(
            xml_string, profile: Profile.instance
          )
          pres = presentation_xml ||
            (presentation_input?(xml_string) ? xml_string : nil)
          context = Transformer::Context.new(source, presentation_xml: pres)
          Transformer::DocumentTransformer.new(context).transform(source)
        end

        # A presentation-typed document carries rendered content (e.g.
        # requirement provision tables); wiring it into the context keeps
        # the transform 1:1 with the rendered output.
        def presentation_input?(xml_string)
          PRESENTATION_TYPE_RE.match?(xml_string)
        end

        private

        def transform_xml(xml_string)
          source = Transformer::SourceDocument.parse(
            xml_string, profile: Profile.instance
          )
          pres = presentation_input?(xml_string) ? xml_string : nil
          context = Transformer::Context.new(source, presentation_xml: pres)
          Transformer::DocumentTransformer.new(context)
            .transform_to_xml(source)
        end

        def read_input(input)
          input.is_a?(String) ? input : input.read
        end
      end
    end
  end
end
