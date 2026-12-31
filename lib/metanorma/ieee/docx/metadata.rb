# frozen_string_literal: true

require "nokogiri"

module Metanorma
  module Ieee
    module Docx
      # The document's cover and header values, as the legacy Word converter
      # reads them from Presentation XML, and what its contents list.
      module Metadata
        PRESENTATION = "//*[local-name()='presentation-metadata']"
        # The captions a list of tables or figures names.
        CAPTIONED = "//*[local-name()='%s'][*[local-name()='fmt-name']]" \
                    "[not(ancestor::*[local-name()='figure'])]"

        module_function

        def of(xml)
          docxml = Nokogiri::XML(xml, &:huge)
          docxml.root.default_namespace = ""
          converter = converter_for(docxml)
          converter.info(docxml, nil)
            .merge(title_statement: title_statement(docxml))
            .merge(contents(docxml))
        end

        def converter_for(docxml)
          converter = Metanorma::Ieee::Presentation::XrefHost.new({})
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

        def contents(docxml)
          levels = docxml.at("#{PRESENTATION}/*[local-name()=" \
                             "'doc-toc-heading-levels']")
          {
            toc_levels: levels ? levels.text.to_i : 2,
            caption_lists: caption_lists(docxml),
          }
        end

        # The lists of figures and tables asked for: their title and
        # captions.
        def caption_lists(docxml)
          docxml.xpath("#{PRESENTATION}/*[local-name()='toc']").map do |toc|
            type = toc["type"]
            { type: type, title: toc.text.strip,
              entries: captions(docxml, type) }
          end
        end

        def captions(docxml, type)
          docxml.xpath(format(CAPTIONED, type)).map do |node|
            [node["anchor"] || node["id"], caption_text(node)]
          end
        end

        def caption_text(node)
          name = node.at_xpath("./*[local-name()='fmt-name']").dup
          name.xpath(".//*[local-name()='fn']").each(&:remove)
          name.xpath(".//*[local-name()='tab']").each { |t| t.replace(" ") }
          name.text.split.join(" ")
        end
      end
    end
  end
end
