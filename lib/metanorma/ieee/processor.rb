require "metanorma/processor"
require "fileutils"
require "tmpdir"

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

      def output(isodoc_node, inname, outname, format, options = {})
        options_preprocess(options)
        case format
        when :html
          fonts = { body: options[:bodyfont], header: options[:headerfont],
                    monospace: options[:monospacefont] }.compact
          Metanorma::Core::Isodoc.create(
            :ieee, presxml: false, html_engine: :document,
                   lang: options[:language] || "en",
                   script: options[:script] || "Latn",
                   fonts: fonts.empty? ? nil : fonts
          ).convert(inname, isodoc_node, nil, outname)
        when :doc, :docx
          output_docx(isodoc_node || File.read(inname, encoding: "utf-8"),
                      outname)
        when :pdf
          IsoDoc::Ieee::PdfConvert.new(options).convert(inname, isodoc_node,
                                                        nil, outname)
        when :presentation
          IsoDoc::Ieee::PresentationXMLConvert.new(options).convert(
            inname, isodoc_node, nil, outname
          )
        when :ieee
          IsoDoc::Ieee::IeeeXMLConvert.new(options)
            .convert(inname, isodoc_node, nil, outname)
        else
          super
        end
      end

      private

      def output_docx(xml, outname)
        require "isodoc/ieee/docx/adapter"
        xml = xml.to_xml if xml.respond_to?(:to_xml)
        adapter = IsoDoc::Ieee::Docx::Adapter.new
        return adapter.convert(xml, outname) if File.extname(outname) == ".docx"

        # The adapter writes MHTML for a .doc path, so build a DOCX first.
        Dir.mktmpdir("ieee-docx", File.dirname(outname)) do |dir|
          docx = File.join(dir, "out.docx")
          adapter.convert(xml, docx)
          FileUtils.mv(docx, outname)
        end
      end
    end
  end
end
