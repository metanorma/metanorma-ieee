require "asciidoctor"
require "metanorma-standoc"
require "fileutils"
require "metanorma-utils"
require_relative "front"

module Metanorma
  module Ieee
    class Converter < Standoc::Converter
      register_for "ieee"

      def init(node)
        super
        @document_scheme ||= "ieee-sa-2021"
        @hierarchical_assets = node.attr("hierarchical-object-numbering")
      end

      PREFACE_CLAUSE_NAMES =
        %w(abstract foreword introduction acknowledgements participants
           metanorma-extension misc-container).freeze

      def sectiontype_streamline(ret)
        case ret
        when "definitions", "definitions, acronyms and abbreviations"
          "terms and definitions"
        when "acronyms and abbreviations" then "symbols and abbreviated terms"
        else super
        end
      end

      def clause_attrs_preprocess(attrs, node)
        case node.title.downcase
        when "purpose" then attrs[:type] = "purpose"
        when "overview" then attrs[:type] = "overview"
        when "scope" then attrs[:type] = "scope"
        when "word usage" then attrs[:type] = "word-usage"
        when "participants" then attrs[:type] = "participants"
        end
        super
      end

      def termsource_attrs(node, matched)
        ret = super
        node.option? "adapted" and ret[:status] = "adapted"
        ret
      end

      def outputs(node, ret)
        File.open("#{@filename}.xml", "w:UTF-8") { |f| f.write(ret) }
        presentation_xml_converter(node).convert("#{@filename}.xml")
        html_converter(node).convert("#{@filename}.presentation.xml",
                                     nil, false, "#{@filename}.html")
        doc_converter(node).convert("#{@filename}.presentation.xml",
                                    nil, false, "#{@filename}.docx")
        node.attr("no-pdf") or
          pdf_converter(node)&.convert("#{@filename}.presentation.xml",
                                       nil, false, "#{@filename}.pdf")
      end

      def html_extract_attributes(node)
        super.merge(hierarchicalassets:
                    node.attr("hierarchical-object-numbering"),
                    ieeedtd: node.attr("ieee-dtd"))
      end

      def doc_extract_attributes(node)
        super.merge(hierarchicalassets:
                    node.attr("hierarchical-object-numbering"),
                    ulstyle: "l11", olstyle: "l16")
      end

      def presentation_xml_converter(node)
        Metanorma::Ieee::Presentation::XMLConvert
          .new(html_extract_attributes(node)
          .merge(output_formats: ::Metanorma::Ieee::Processor.new.output_formats))
      end

      # HTML comes from the document-model engine (metanorma-core); the old
      # IsoDoc HTML converter is removed.
      def html_converter(node)
        Metanorma::Core::Isodoc.create(
          :ieee, presxml: false, html_engine: :document,
                 lang: node&.attr("language") || "en",
                 script: (node && html_extract_attributes(node)[:script]) ||
                  "Latn",
                 fonts: document_fonts(node)
        )
      end

      def pdf_converter(node)
        return nil if node.attr("no-pdf")

        Metanorma::Ieee::PdfConvert.new(pdf_extract_attributes(node))
      end

      # Word output is a DOCX package from the IEEE DOCX adapter.
      def doc_converter(node)
        Metanorma::Ieee::Docx::Converter.new(doc_extract_attributes(node))
      end

      # IEEE JATS output is produced from presentation XML by the
      # model-driven Metanorma::Ieee::Jats transformer.
      def ieee_xml_converter(node)
        return nil if node.attr("no-pdf")

        Metanorma::Ieee::Jats::Converter.new(html_extract_attributes(node))
      end
    end
  end
end

require_relative "log"
