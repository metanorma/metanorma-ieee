# frozen_string_literal: true

require_relative "ooxml"

module IsoDoc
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

        def self.num_id(list)
          list + 1
        end

        def initialize(lists)
          @lists = lists
        end

        def to_xml
          abstracts = @lists.sort.map { |n, levels| abstract(n, levels) }
          nums = @lists.keys.sort.map do |n|
            "<w:num w:numId=\"#{self.class.num_id(n)}\">" \
              "<w:abstractNumId w:val=\"#{n}\"/></w:num>"
          end
          "<w:numbering #{Template::NAMESPACES}>" \
            "#{abstracts.join}#{nums.join}</w:numbering>"
        end

        private

        def abstract(number, levels)
          xml = (1..9).map { |i| level(levels, i) }
          "<w:abstractNum w:abstractNumId=\"#{number}\">" \
            "#{xml.join}</w:abstractNum>"
        end

        def level(levels, depth)
          css = Ooxml.expand(levels[depth] || [])
          format = list_format(levels, css)
          "<w:lvl w:ilvl=\"#{depth - 1}\"><w:start w:val=\"1\"/>" \
            "<w:numFmt w:val=\"#{format}\"/>#{suffix(css)}" \
            "<w:lvlText w:val=\"#{level_text(format, css, depth)}\"/>" \
            "<w:lvlJc w:val=\"left\"/>" \
            "<w:pPr>#{level_indent(css, depth)}</w:pPr>" \
            "#{bullet_font(format)}</w:lvl>"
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
          return "\u{F0B7}" if format == "bullet"

          text = css["mso-level-text"]
          return "%#{depth}." unless text

          Ooxml.escape(text.delete_prefix('"').delete_suffix('"').delete("\\"))
        end

        def level_indent(css, depth)
          left = Ooxml.twips(css["margin-left"]) || ((depth - 1) * 360)
          first = Ooxml.twips(css["text-indent"]) || 0
          "<w:ind w:left=\"#{left}\" w:hanging=\"#{-first}\"/>"
        end

        def bullet_font(format)
          return "" unless format == "bullet"

          "<w:rPr><w:rFonts w:ascii=\"Symbol\" w:hAnsi=\"Symbol\" " \
            "w:hint=\"default\"/></w:rPr>"
        end
      end
    end
  end
end
