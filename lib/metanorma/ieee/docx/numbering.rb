# frozen_string_literal: true

require_relative "ooxml"

module Metanorma
  module Ieee
    module Docx
      # word/numbering.xml from the @list rules of the legacy stylesheets.
      # List +n+ of the stylesheet (l20 and so on) becomes numId n + 1.
      class Numbering
        FORMATS = { "alpha-lower" => "lowerLetter",
                    "alpha-upper" => "upperLetter",
                    "roman-lower" => "lowerRoman",
                    "roman-upper" => "upperRoman",
                    "bullet" => "bullet" }.freeze
        BULLET = "\u{F0B7}"

        def self.num_id(list)
          list + 1
        end

        def initialize(lists, styles = {})
          @lists = lists
          @styles = styles
        end

        def to_xml
          abstracts = @lists.keys.sort.map { |n| abstract(n) }
          nums = @lists.keys.sort.map do |n|
            "<w:num w:numId=\"#{self.class.num_id(n)}\">" \
              "<w:abstractNumId w:val=\"#{n}\"/></w:num>"
          end
          "<w:numbering #{Template::NAMESPACES}>" \
            "#{abstracts.join}#{nums.join}</w:numbering>"
        end

        # Level +depth+ of list +number+, its number format and label text
        # replaced by +format+ and +text+ where given.
        def level(number, depth, format: nil, text: nil, style: nil)
          levels = @lists.fetch(number, {})
          css = Ooxml.expand(levels[depth] || [])
          format ||= list_format(levels, css)
          text ||= level_text(format, css, depth)
          "<w:lvl w:ilvl=\"#{depth - 1}\"><w:start w:val=\"1\"/>" \
            "<w:numFmt w:val=\"#{format}\"/>#{link(style)}#{suffix(css)}" \
            "<w:lvlText w:val=\"#{text}\"/><w:lvlJc w:val=\"left\"/>" \
            "<w:pPr>#{level_indent(css, depth)}</w:pPr>" \
            "#{level_font(format, css)}</w:lvl>"
        end

        private

        def abstract(number)
          xml = (1..9).map do |depth|
            style = @styles[[self.class.num_id(number), depth - 1]]
            level(number, depth, style: style)
          end
          "<w:abstractNum w:abstractNumId=\"#{number}\">" \
            "#{xml.join}</w:abstractNum>"
        end

        def link(style)
          style ? "<w:pStyle w:val=\"#{style}\"/>" : ""
        end

        # A bulleted list stays bulleted at the levels it does not define.
        def list_format(levels, css)
          own = css["mso-level-number-format"]
          first = Ooxml.expand(levels[1] || [])["mso-level-number-format"]
          FORMATS.fetch(own || (first == "bullet" ? first : nil), "decimal")
        end

        def suffix(css)
          case css["mso-level-suffix"]
          when "space" then "<w:suff w:val=\"space\"/>"
          when "none" then "<w:suff w:val=\"nothing\"/>"
          else ""
          end
        end

        def level_text(format, css, depth)
          text = css["mso-level-text"].to_s.delete_prefix('"')
            .delete_suffix('"').delete("\\")
          return Ooxml.escape(text) unless text.empty?

          format == "bullet" ? BULLET : "%#{depth}."
        end

        def level_indent(css, depth)
          left = Ooxml.twips(css["margin-left"]) || ((depth - 1) * 360)
          first = Ooxml.twips(css["text-indent"]) || 0
          "<w:ind w:left=\"#{left}\" w:hanging=\"#{-first}\"/>"
        end

        # The bullet's symbol font; for a number, the label's font, size and
        # colour where the list sets them.
        def level_font(format, css)
          return bullet_font(css) if format == "bullet"

          label = css.slice("font-family", "color", "text-transform")
          label["font-size"] = css["mso-ansi-font-size"]
          label["font-weight"] = css["mso-ansi-font-weight"]
          run = Ooxml.run_properties(label.compact)
          run.empty? ? "" : "<w:rPr>#{run}</w:rPr>"
        end

        def bullet_font(css)
          name = css["font-family"].to_s.delete("\"'").split(",").first ||
            "Symbol"
          "<w:rPr><w:rFonts w:ascii=\"#{name}\" w:hAnsi=\"#{name}\" " \
            "w:hint=\"default\"/></w:rPr>"
        end
      end
    end
  end
end
