# frozen_string_literal: true

require "zip"
require_relative "ooxml"
require_relative "layout"

module Metanorma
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

        # Bulleted items keep the space after them, unlike other lists.
        SPACED_ITEMS = "IEEEStdsUnorderedList"
        # IEEE's Word documents set the lines of a list single spaced, where
        # the legacy stylesheet has an exact line height.
        SINGLE_SPACED = /List(Level\d)?\z/
        LINE_HEIGHT = %w[line-height mso-line-height-rule].freeze
        # An annex title is three single-spaced lines.
        ANNEX_TITLE = { "margin-top" => "18pt",
                        "margin-bottom" => "18pt" }.freeze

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
            "word/numbering.xml" => numbering,
            "word/settings.xml" => "<w:settings #{NAMESPACES}/>",
            "word/header1.xml" => header,
            "word/footer1.xml" => footer,
          )
        end

        # The "Annex A" label is bold, as the title is; the obligation
        # between them is not, so the style itself is not bold.
        def lists
          levels = @stylesheet.lists.fetch(13)
          bold = levels.fetch(1) + [["mso-ansi-font-weight", "bold"]]
          @stylesheet.lists.merge(13 => levels.merge(1 => bold))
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
          paragraphs = @layout.whitepaper? ? white_paper_footer : page_footer
          "<w:ftr #{NAMESPACES}>#{paragraphs.join}</w:ftr>"
        end

        def page_footer
          lines = @footer.map do |line|
            paragraph("Footer", text_run(line), "center")
          end
          [paragraph("Footer", page_field, "center"), *lines]
        end

        # The page number and "IEEE SA" at the left, the copyright at the
        # right.
        def white_paper_footer
          tab = "<w:tabs><w:tab w:val=\"clear\" w:pos=\"4320\"/>" \
                "<w:tab w:val=\"clear\" w:pos=\"8640\"/>" \
                "<w:tab w:val=\"right\" w:pos=\"#{@layout.text_width}\"/>" \
                "</w:tabs>"
          runs = [page_field, text_run("   IEEE SA"), "<w:r><w:tab/></w:r>",
                  small_run(@footer.first)]
          ["<w:p><w:pPr><w:pStyle w:val=\"FooterNew\"/>#{tab}</w:pPr>" \
           "#{runs.join}</w:p>"]
        end

        def small_run(text)
          "<w:r><w:rPr><w:b w:val=\"0\"/><w:sz w:val=\"14\"/></w:rPr>" \
            "<w:t xml:space=\"preserve\">#{Ooxml.escape(text)}</w:t></w:r>"
        end

        def paragraph(style, runs, align = nil)
          jc = align && "<w:jc w:val=\"#{align}\"/>"
          "<w:p><w:pPr><w:pStyle w:val=\"#{style}\"/>#{jc}</w:pPr>#{runs}</w:p>"
        end

        def text_run(text)
          "<w:r><w:t xml:space=\"preserve\">#{Ooxml.escape(text)}</w:t></w:r>"
        end

        def page_field
          keep = "xml:space=\"preserve\""
          code = "<w:r><w:instrText #{keep}> PAGE </w:instrText></w:r>"
          [field_char("begin"), code,
           field_char("separate"), "<w:r><w:t>1</w:t></w:r>",
           field_char("end")].join
        end

        def field_char(type)
          "<w:r><w:fldChar w:fldCharType=\"#{type}\"/></w:r>"
        end

        def numbering
          Numbering.new(lists, level_styles).to_xml
        end

        # The style claiming each list level, where only one does. A level
        # names that style, which is what ties the two in Word's own files.
        def level_styles
          claims = style_definitions
            .group_by { |_, style| list_of(style[:css]) }
          claims.filter_map do |level, styles|
            [level, styles.first.first] if level && styles.one?
          end.to_h
        end

        def styles
          list = style_definitions.map do |id, style|
            paragraph_style(id, style)
          end
          chars = CHARACTER_STYLES.map { |id, rpr| character_style(id, rpr) }
          body_font = Ooxml.fonts(@layout.fonts[:bodyfont])
          "<w:styles #{NAMESPACES}><w:docDefaults><w:rPrDefault><w:rPr>" \
            "#{body_font}<w:lang w:val=\"en-US\"/>" \
            "</w:rPr></w:rPrDefault></w:docDefaults>" \
            "#{list.join}#{chars.join}</w:styles>"
        end

        def style_definitions
          styles = @stylesheet.styles.to_h do |id, style|
            css = Ooxml.expand(style[:declarations])
            css = css.except(*LINE_HEIGHT) if id.match?(SINGLE_SPACED)
            css = css.except("mso-add-space") if id == SPACED_ITEMS
            css = css.except("mso-list") if annex_heading?(id, css)
            [id, style.merge(css: css)]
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
            [id, { name: name, css: annex_css(heading[:css], level) }]
          end.to_h
        end

        # Only the annex styles take the annex list: two styles claiming a
        # level leave a reader to pick which one is numbered.
        def annex_heading?(id, css)
          id.match?(/\AHeading\d\z/) && css["mso-list"].to_s.start_with?("l13 ")
        end

        def annex_css(heading, level)
          css = heading.except("page-break-before")
            .merge("mso-list" => "l13 level#{level}")
          return css unless level == 1

          css.except("font-weight", *LINE_HEIGHT).merge(ANNEX_TITLE)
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
