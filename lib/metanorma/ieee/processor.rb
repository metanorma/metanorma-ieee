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
          doc: "doc",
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

      # The converters of the legacy and intermediate formats.
      CONVERTERS = {
        doc: :WordConvert, pdf: :PdfConvert,
        presentation: :PresentationXMLConvert, ieee: :IeeeXMLConvert
      }.freeze

      def output(isodoc_node, inname, outname, format, options = {})
        options_preprocess(options)
        case format
        when :html then output_html(isodoc_node, inname, outname, options)
        when :docx then output_docx(isodoc_node, inname, outname)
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

      def output_docx(isodoc_node, inname, outname)
        require "isodoc/ieee/docx/adapter"
        xml = isodoc_node || File.read(inname, encoding: "utf-8")
        xml = xml.to_xml if xml.respond_to?(:to_xml)
        IsoDoc::Ieee::Docx::Adapter.new.convert(xml, outname)
      end
    end
  end
end
