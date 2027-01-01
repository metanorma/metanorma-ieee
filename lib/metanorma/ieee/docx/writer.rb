# frozen_string_literal: true

require "moxml"

module Metanorma
  module Ieee
    module Docx
      # Writes paragraphs of plain text, by semantic style key.
      class Writer
        def initialize(resolver, doc)
          @resolver = resolver
          @doc = doc
        end

        # Metadata values are XML fragments; the text of one.
        def plain(value)
          fragment = value.to_s.gsub(%r{<br\b[^>]*>(</br>)?}, "\n")
          Moxml.parse("<root>#{fragment}</root>", strict: false).root.text.strip
        end

        def builder(key)
          para = Uniword::Builder::ParagraphBuilder.new
          style = @resolver.paragraph_style(key)
          para.style = style if style
          para
        end

        def paragraph(key, text, bold_lead: nil, indent: nil)
          para = builder(key)
          para.indent(left: indent) if indent
          para << run(bold_lead, bold: true) if bold_lead
          add_lines(para, text)
          @doc << para
        end

        def blank(count = 1)
          count.times { @doc << Uniword::Builder::ParagraphBuilder.new }
        end

        # A paragraph anchoring the drawing +name+.
        def art(name, suffix = "")
          para = Uniword::Builder::ParagraphBuilder.new
          para.style = "Normal"
          para << run(Artwork.marker(name, suffix))
          @doc << para
        end

        def add_lines(para, text)
          text.to_s.split("\n", -1).each_with_index do |part, index|
            para << line_break if index.positive?
            para << run(part)
          end
        end

        def line_break
          Uniword::Wordprocessingml::Run.new(
            break: Uniword::Wordprocessingml::Break.new,
          )
        end

        def run(text, bold: false)
          run = Uniword::Wordprocessingml::Run.new(text: text.to_s)
          if bold
            run.properties = Uniword::Wordprocessingml::RunProperties.new(
              bold: Uniword::Properties::Bold.new,
            )
          end
          run
        end
      end
    end
  end
end
