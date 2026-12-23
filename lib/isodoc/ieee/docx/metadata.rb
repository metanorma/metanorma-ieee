# frozen_string_literal: true

require "nokogiri"

module IsoDoc
  module Ieee
    module Docx
      # The document's cover and header values, as the legacy Word converter
      # reads them from Presentation XML.
      module Metadata
        module_function

        def of(xml)
          docxml = Nokogiri::XML(xml, &:huge)
          docxml.root.default_namespace = ""
          converter = converter_for(docxml)
          converter.info(docxml, nil)
            .merge(title_statement: title_statement(docxml))
        end

        def converter_for(docxml)
          converter = IsoDoc::Ieee::WordConvert.new({})
          converter.docxml_var_init(docxml)
          converter.convert_i18n_init(docxml)
          language, script = %w[language script].map do |name|
            docxml.at(converter.ns("//bibdata/#{name}"))&.text
          end
          converter.metadata_init(language || "en", script || "Latn", nil,
                                  converter.i18n)
          converter
        end

        # The title as Presentation XML prints it above the body, with its
        # "IEEE Standard for" or "Draft Amendment for" prefix.
        def title_statement(docxml)
          docxml.at("//*[local-name()='p'][@class='zzSTDTitle1']")
            &.inner_html
        end
      end
    end
  end
end
