require "metanorma/processor"

module Metanorma
  module Ieee
    class Processor < Metanorma::Processor
      def initialize
        @short = :ieee
        @input_format = :asciidoc
        @asciidoctor_backend = :ieee
      end

      def output_formats
        super.merge(
          html: "html",
          doc: "docx",
          docx: "docx",
          pdf: "pdf",
          ieee: "ieee.xml",
        )
      end

      def fonts_manifest
        {
          "Arial" => nil,
          "Courier New" => nil,
          "Times New Roman" => nil,
          "Source Han Sans" => nil,
          "Source Han Sans Normal" => nil,
          "STIX Two Math" => nil,
          "Montserrat" => [400, 800],
        }
      end

      def version
        "Metanorma::Ieee #{Metanorma::Ieee::VERSION}"
      end

      # The converters of the PDF and intermediate formats.
      CONVERTERS = {
        pdf: :PdfConvert, presentation: :PresentationXMLConvert,
        ieee: :IeeeXMLConvert
      }.freeze

      # :doc is another name for :docx: both go to the IEEE DOCX adapter,
      # and the file written is a .docx package.
      def output(isodoc_node, inname, outname, format, options = {})
        options_preprocess(options)
        case format
        when :html then output_html(isodoc_node, inname, outname, options)
        when :doc, :docx
          IsoDoc::Ieee::Docx::Converter.new(options)
            .convert(inname, isodoc_node, nil, outname)
        when *CONVERTERS.keys
          IsoDoc::Ieee.const_get(CONVERTERS[format]).new(options)
            .convert(inname, isodoc_node, nil, outname)
        else
          super
        end
      end

      private

      def output_html(isodoc_node, inname, outname, options)
        Metanorma::Core::Isodoc.create(
          :ieee, presxml: false, html_engine: :document,
                 lang: options[:language] || "en",
                 script: options[:script] || "Latn", fonts: html_fonts(options)
        ).convert(inname, isodoc_node, nil, outname)
      end

      def html_fonts(options)
        fonts = { body: options[:bodyfont], header: options[:headerfont],
                  monospace: options[:monospacefont] }.compact
        fonts unless fonts.empty?
      end
    end
  end
end
