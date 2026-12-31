require "metanorma/processor"

module Metanorma
  module Ieee
    class Processor < Metanorma::Processor
      # :doc and :docx write the same file, on two threads when both are
      # asked for.
      DOCX_LOCK = Thread::Mutex.new

      def initialize
        @short = :ieee
        @input_format = :asciidoc
        @asciidoctor_backend = :ieee
      end

      # Both Word formats and the IEEE STS / IEEE JATS outputs need the fmt-*
      # renderings of presentation XML: from semantic XML the participants,
      # numbers and labels come out raw.
      def use_presentation_xml(ext)
        return true if %i[doc docx sts ieee].include?(ext)

        super
      end

      def output_formats
        super.merge(
          html: "html",
          doc: "docx",
          docx: "docx",
          pdf: "pdf",
          ieee: "ieee.xml",
          sts: "sts.xml",
        )
      end

      # The IEEE STS v2.0 (IEEE-2.0) output runs through the shared
      # Metanorma::Document::Sts engine with the :ieee profile.
      def document_transformers
        {
          sts: {
            reader: Metanorma::Ieee::Document::Root,
            transformer: Metanorma::Ieee::Sts::Transformer::Standard,
            strip_default_namespace: true,
          },
        }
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
        pdf: :PdfConvert, presentation: :"Presentation::XMLConvert"
      }.freeze

      # :doc is another name for :docx: both go to the IEEE DOCX adapter,
      # and the file written is a .docx package.
      def output(isodoc_node, inname, outname, format, options = {})
        options_preprocess(options)
        case format
        when :html then output_html(isodoc_node, inname, outname, options)
        when :doc, :docx
          DOCX_LOCK.synchronize do
            Metanorma::Ieee::Docx::Converter.new(options)
              .convert(inname, isodoc_node, nil, outname)
          end
        when :ieee
          output_ieee(isodoc_node, inname, outname)
        when *CONVERTERS.keys
          klass = format == :presentation ?
            Metanorma::Ieee::Presentation::XMLConvert :
            Metanorma::Ieee.const_get(CONVERTERS[format])
          klass.new(options).convert(inname, isodoc_node, nil, outname)
        else
          super
        end
      end

      private

      def output_ieee(isodoc_node, inname, outname)
        xml = case isodoc_node
              when String then isodoc_node
              when nil then File.read(inname, encoding: "utf-8")
              else isodoc_node.to_xml
              end
        File.write(outname, Metanorma::Ieee::Jats.convert(xml))
      end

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
