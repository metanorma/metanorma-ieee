# frozen_string_literal: true

require_relative "tabbed_rows"

module Metanorma
  module Ieee
    module Docx
      # The feedback statement: the first footnote of the abstract page, with
      # no number, its table rows as tabbed lines.
      class Feedback
        include Metanorma::Iso::Docx::ModelUtils
        include TabbedRows

        # The statement legacy IEEE output sets in italics.
        ITALIC_CLAUSE = 4
        PARAGRAPH = Metanorma::Document::Components::Paragraphs::ParagraphBlock

        def initialize(resolver:, inline_renderer:, front:)
          @resolver = resolver
          @inline_renderer = inline_renderer
          @front = front
        end

        # Anchors the footnote of +statements+ in a paragraph of +doc+, and
        # returns its id.
        def render(statements, doc)
          lines = lines_of(statements)
          return if lines.empty?

          reference = doc.footnote do |para|
            para.style = @resolver.paragraph_style(:feedback)
          end
          id = reference.footnote_reference.id
          fill(doc.model.footnotes.footnote_entries.last, lines)
          anchor(reference, doc)
          id
        end

        private

        def anchor(reference, doc)
          para = Uniword::Builder::ParagraphBuilder.new
          para.style = @resolver.paragraph_style(:feedback_anchor)
          para << reference
          doc << para
        end

        def fill(entry, lines)
          first, *rest = lines
          first.call(entry.paragraphs.first)
          rest.each do |line|
            para = paragraph(:feedback)
            line.call(para.model)
            entry.paragraphs << para.model
          end
        end

        # A line writes one paragraph of the footnote; clauses are parted by
        # an empty one.
        def lines_of(statements)
          clauses = Array(statements)
            .flat_map { |statement| @front.subsections(statement) }
          blocks = clauses.each_with_index.map do |clause, index|
            key = index == ITALIC_CLAUSE ? :feedback_italic : :feedback
            clause_lines(clause, key)
          end
          blocks.reject(&:empty?).flat_map { |b| [empty_line, *b] }.drop(1)
        end

        def empty_line
          ->(_para) {}
        end

        def clause_lines(clause, key)
          elements(clause).flat_map do |child|
            case child
            when TABLE then table_lines(child)
            when PARAGRAPH then [line(key, child)]
            else []
            end
          end
        end

        def elements(node)
          list = []
          each_ordered_element(node) do |type, child|
            list << child if type == :element
          end
          list
        end

        def line(key, node)
          lambda do |para|
            style(para, key)
            write(para) { |builder| @inline_renderer.render(node, builder) }
          end
        end

        def table_lines(table)
          table_rows(table).map do |row|
            ->(para) { write(para) { |builder| write_row(row, builder) } }
          end
        end

        def style(para, key)
          para.properties ||=
            Uniword::Wordprocessingml::ParagraphProperties.new
          para.properties.style = Uniword::Properties::StyleReference
            .new(value: @resolver.paragraph_style(key))
        end

        # Runs a block on a builder of the footnote paragraph +para+, whose
        # links belong to the footnotes part.
        def write(para)
          builder = Uniword::Builder::ParagraphBuilder.new(para)
          @inline_renderer.with_footnote_body { yield builder }
        end

        def paragraph(key)
          para = Uniword::Builder::ParagraphBuilder.new
          para.style = @resolver.paragraph_style(key)
          para
        end
      end
    end
  end
end
