require "metanorma/output"
require "fileutils"

module Metanorma
  module Ieee
    # A {Converter} implementation that generates PDF HTML output, and a
    # document schema encapsulation of the document for validation
    class PdfConvert < ::Metanorma::Output::XslfoConvert
      def presentation_xml_converter
        Presentation::XMLConvert.new(language: @lang, script: @script)
      end

      def initialize(options)
        @libdir = File.expand_path("../../isodoc/ieee", __dir__)
        super
      end

      def pdf_stylesheet(docxml)
        doctype = docxml&.at(ns("//bibdata/ext/subdoctype"))&.text
        if %w(amendment corrigendum erratum).include?(doctype)
          "ieee.amendment.xsl"
        else
          "ieee.standard.xsl"
        end
      end
    end
  end
end
