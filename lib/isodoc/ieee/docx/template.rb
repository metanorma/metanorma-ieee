# frozen_string_literal: true

require "zip"
require_relative "ooxml"
require_relative "layout"

module IsoDoc
  module Ieee
    module Docx
      # Writes the IEEE Word template that the ISO DOCX adapter fills: the
      # styles and lists of the layout, and the running header and footer.
      class Template
        W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
        R = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
        NAMESPACES = "xmlns:w=\"#{W}\" xmlns:r=\"#{R}\"".freeze
        TYPES = "application/vnd.openxmlformats-officedocument.wordprocessingml"
        PACKAGE = "application/vnd.openxmlformats-package"
        PACKAGE_NS = "http://schemas.openxmlformats.org/package/2006"
        DECLARATION =
          %(<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n)

        # Package parts and their content types.
        CONTENT_TYPES = {
          "document" => "document.main", "styles" => "styles",
          "numbering" => "numbering", "settings" => "settings",
          "header1" => "header", "footer1" => "footer"
        }.freeze

        HEADER_RID = "rId10"
        FOOTER_RID = "rId11"

        # Styles that are Word's own, or built from another rule.
        CHARACTER_STYLES = {
          "Hyperlink" => "<w:color w:val=\"0000FF\"/><w:u w:val=\"single\"/>",
          "FootnoteReference" => "<w:vertAlign w:val=\"superscript\"/>",
          "InlineCode" => "<w:rFonts w:ascii=\"Courier New\" " \
                          "w:hAnsi=\"Courier New\" w:cs=\"Courier New\"/>",
        }.freeze

        # +header+ is a list of lines; +footer+ a list of lines printed
        # under the page number.
        def initialize(layout, header:, footer:)
          @layout = layout
          @header = header
          @footer = footer
          @stylesheet = layout.stylesheet
        end

        def write(path)
          Zip::File.open(path, create: true) do |zip|
            parts.each do |name, xml|
              zip.get_output_stream(name) { |out| out.write(DECLARATION, xml) }
            end
          end
          path
        end

        private

        def parts
          package_parts.merge(
            "word/document.xml" => document,
            "word/styles.xml" => styles,
            "word/numbering.xml" => Numbering.new(@stylesheet.lists).to_xml,
            "word/settings.xml" => "<w:settings #{NAMESPACES}/>",
            "word/header1.xml" => header,
            "word/footer1.xml" => footer,
          )
        end

        def package_parts
          {
            "[Content_Types].xml" => content_types,
            "_rels/.rels" => package_rels,
            "word/_rels/document.xml.rels" => document_rels,
          }
        end

        def content_types
          defaults = [["rels", "#{PACKAGE}.relationships+xml"],
                      ["xml", "application/xml"]].map do |extension, type|
            "<Default Extension=\"#{extension}\" ContentType=\"#{type}\"/>"
          end
          "<Types xmlns=\"#{PACKAGE_NS}/content-types\">" \
            "#{defaults.join}#{overrides.join}</Types>"
        end

        def overrides
          CONTENT_TYPES.map do |part, type|
            "<Override PartName=\"/word/#{part}.xml\" " \
              "ContentType=\"#{TYPES}.#{type}+xml\"/>"
          end
        end

        def relationships(list)
          rels = list.map do |id, type, target|
            "<Relationship Id=\"#{id}\" Type=\"#{R}/#{type}\" " \
              "Target=\"#{target}\"/>"
          end
          "<Relationships xmlns=\"#{PACKAGE_NS}/relationships\">" \
            "#{rels.join}</Relationships>"
        end

        def package_rels
          relationships([["rId1", "officeDocument", "word/document.xml"]])
        end

        def document_rels
          relationships([["rId1", "styles", "styles.xml"],
                         ["rId2", "numbering", "numbering.xml"],
                         ["rId3", "settings", "settings.xml"],
                         [HEADER_RID, "header", "header1.xml"],
                         [FOOTER_RID, "footer", "footer1.xml"]])
        end

        def document
          "<w:document #{NAMESPACES}><w:body><w:p/></w:body></w:document>"
        end

        def header
          lines = @header.map { |line| paragraph("Header", text_run(line)) }
          lines << paragraph("Header", "") if lines.empty?
          "<w:hdr #{NAMESPACES}>#{lines.join}</w:hdr>"
        end

        def footer
          align = @layout.whitepaper? ? "right" : "center"
          page = paragraph("Footer", page_field, align)
          lines = @footer.map do |line|
            paragraph("Footer", text_run(line), align)
          end
          "<w:ftr #{NAMESPACES}>#{page}#{lines.join}</w:ftr>"
        end

        def paragraph(style, runs, align = nil)
          jc = align && "<w:jc w:val=\"#{align}\"/>"
          "<w:p><w:pPr><w:pStyle w:val=\"#{style}\"/>#{jc}</w:pPr>#{runs}</w:p>"
        end

        def text_run(text)
          "<w:r><w:t xml:space=\"preserve\">#{Ooxml.escape(text)}</w:t></w:r>"
        end

        def page_field
          [field_char("begin"),
           "<w:r><w:instrText xml:space=\"preserve\"> PAGE </w:instrText></w:r>",
           field_char("separate"), "<w:r><w:t>1</w:t></w:r>",
           field_char("end")].join
        end

        def field_char(type)
          "<w:r><w:fldChar w:fldCharType=\"#{type}\"/></w:r>"
        end

        def styles
          list = style_definitions.map do |id, style|
            paragraph_style(id, style)
          end
          chars = CHARACTER_STYLES.map { |id, rpr| character_style(id, rpr) }
          "<w:styles #{NAMESPACES}><w:docDefaults><w:rPrDefault><w:rPr>" \
            "#{Ooxml.fonts(@layout.fonts[:bodyfont])}<w:lang w:val=\"en-US\"/>" \
            "</w:rPr></w:rPrDefault></w:docDefaults>" \
            "#{list.join}#{chars.join}</w:styles>"
        end

        def style_definitions
          styles = @stylesheet.styles.transform_values do |style|
            style.merge(css: Ooxml.expand(style[:declarations]))
          end
          styles.merge(annex_styles(styles))
        end

        # IEEE numbers annexes and their clauses with list l13, on the
        # plain Word heading formatting. Annex titles start on a new page
        # through a page break, not through the style.
        def annex_styles(styles)
          (1..6).filter_map do |level|
            heading = styles["Heading#{level}"] or next
            id, name = if level == 1
                         ["IEEEStdsAnnex", "IEEEStds Annex"]
                       else
                         ["IEEEStdsAnnexHeading#{level}",
                          "IEEEStds Annex Heading #{level}"]
                       end
            css = heading[:css].except("page-break-before")
              .merge("mso-list" => "l13 level#{level}")
            [id, { name: name, css: css }]
          end.to_h
        end

        def paragraph_style(id, style)
          css = style[:css]
          properties = Ooxml.paragraph_properties(css, num: list_of(css))
          "<w:style w:type=\"paragraph\" w:styleId=\"#{id}\"#{default(id)}>" \
            "<w:name w:val=\"#{Ooxml.escape(style[:name])}\"/><w:qFormat/>" \
            "<w:pPr>#{properties}</w:pPr>" \
            "<w:rPr>#{Ooxml.run_properties(css)}</w:rPr></w:style>"
        end

        def default(id)
          id == "Normal" ? " w:default=\"1\"" : ""
        end

        def character_style(id, properties)
          "<w:style w:type=\"character\" w:styleId=\"#{id}\">" \
            "<w:name w:val=\"#{id}\"/><w:rPr>#{properties}</w:rPr></w:style>"
        end

        def list_of(css)
          list, level = css["mso-list"].to_s.match(/l(\d+) level(\d)/)&.captures
          return unless list && @layout.word_numbered.include?(list.to_i)

          [Numbering.num_id(list.to_i), level.to_i - 1]
        end
      end
    end
  end
end
