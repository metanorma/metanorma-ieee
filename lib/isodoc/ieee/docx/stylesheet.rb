# frozen_string_literal: true

module IsoDoc
  module Ieee
    module Docx
      # Reads the paragraph styles and list definitions of the legacy IEEE
      # Word stylesheets, so the DOCX styles follow IEEE's Word design from
      # one source. The stylesheets are read, never changed.
      class Stylesheet
        # Word's built-in styles keep their Word style id and name.
        BUILTIN = {
          "MsoNormal" => ["Normal", "Normal"],
          "MsoHeader" => ["Header", "header"],
          "MsoFooter" => ["Footer", "footer"],
          "MsoFootnoteText" => ["FootnoteText", "footnote text"],
          "MsoCaption" => ["Caption", "caption"],
          "MsoBodyText" => ["BodyText", "Body Text"],
        }.freeze

        attr_reader :styles, :lists

        # +paths+ are read in order, later rules overriding earlier ones.
        # +variables+ are the SCSS variables (fonts and sizes).
        def initialize(paths, variables)
          @styles = {}
          @lists = Hash.new { |h, k| h[k] = {} }
          paths.each do |path|
            read(File.read(path, encoding: "utf-8"), variables)
          end
        end

        private

        def read(css, variables)
          css = css.gsub(%r{/\*.*?\*/}m, "").gsub(/\{%.*?%\}/m, "")
          variables.each { |k, v| css = css.gsub(/\$#{k}(?![a-z])/i, v.to_s) }
          css.scan(/([^{}]+)\{([^{}]*)\}/) do |selector, body|
            read_rule(selector.strip.lines.last.to_s.strip, declarations(body))
          end
        end

        def declarations(body)
          body.split(";").each_with_object([]) do |declaration, list|
            key, value = declaration.split(":", 2)
            list << [key.strip, value.strip] if value
          end
        end

        def read_rule(selector, declarations)
          if (list = selector.match(/\A@list\s+l(\d+):level(\d)/))
            level = @lists[list[1].to_i]
            level[list[2].to_i] = (level[list[2].to_i] || []) + declarations
          elsif (name = style_class(selector))
            add_style(name, declarations)
          end
        end

        def style_class(selector)
          first = selector.split(",").first.to_s.strip
          return "h#{$1}" if first =~ /\Ah([1-9])\z/

          first[/\Ap\.([A-Za-z][A-Za-z0-9_-]*)\z/, 1]
        end

        def add_style(css_class, declarations)
          id, name = identity(css_class, declarations.to_h["mso-style-name"])
          style = @styles[id] ||= { name: name, declarations: [] }
          style[:declarations] += declarations
        end

        def identity(css_class, style_name)
          return BUILTIN[css_class] if BUILTIN[css_class]
          if (level = css_class[/\Ah([1-9])\z/, 1])
            return ["Heading#{level}", "heading #{level}"]
          end
          if (level = css_class[/\AMsoToc([1-9])\z/, 1])
            return ["TOC#{level}", "toc #{level}"]
          end

          name = style_name && style_name.delete('"\\')
          [css_class.sub(/\AMso/, ""), name || css_class]
        end
      end
    end
  end
end
