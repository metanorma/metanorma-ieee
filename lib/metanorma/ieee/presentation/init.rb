require "metanorma/presentation"
require_relative "metadata"
require_relative "xref"
require_relative "../i18n"
require_relative "base_convert"

module Metanorma
  module Ieee
    module Presentation
    module Init
      def metadata_init(lang, script, locale, i18n)
        @meta = Metadata.new(lang, script, locale, i18n)
      end

      def xref_init(lang, script, _klass, i18n, options)
        options = options.merge(hierarchicalassets: @hierarchical_assets)
        @xrefs = Xref.new(lang, script, xref_host(lang, script), i18n, options)
      end

      def xref_host(lang, script)
        XrefHost.new(language: lang, script: script)
      end

      def i18n_init(lang, script, locale, i18nyaml = nil)
        @i18n = I18n.new(lang, script, locale: locale,
                                       i18nyaml: i18nyaml || @i18nyaml)
      end

      def bibrenderer
        require_relative "../citation_style"

        Metanorma::Ieee::CitationStyle
          .new(language: @lang, script: @script, i18nhash: @i18n.get)
      end

      def fileloc(loc)
        File.join(File.dirname(__FILE__), loc)
      end
    end

    # The IEEE converter behaviour without an output-format (Word or HTML)
    # stack: what Xref asks for clause XPaths, and what reads the cover
    # metadata for DOCX and validation.
    class XrefHost < Metanorma::Presentation::Convert
      def initialize(options)
        @libdir = File.dirname(__FILE__)
        super
      end

      include BaseConvert
      include Init
    end
  end
end
end
