# frozen_string_literal: true

require_relative "tabbed_rows"

module Metanorma
  module Ieee
    module Docx
      # Renders the front matter: the preface sections and the boilerplate
      # statements, which IEEE styles by their place and paragraph type.
      class FrontMatter
        include Metanorma::Iso::Docx::ModelUtils
        include Metanorma::Iso::Docx::Renderers::Base
        include TabbedRows

        TITLE_ELEMENTS = [
          Metanorma::Document::Components::Inline::FmtTitleElement,
          Metanorma::Document::Components::Inline::TitleWithAnnotationElement,
          Metanorma::Document::Components::Inline::VariantTitleElement,
          Metanorma::Document::Components::Inline::FmtXrefLabelElement,
        ].select { |k| k }.freeze
        PARAGRAPH = Metanorma::Document::Components::Paragraphs::ParagraphBlock
        ADMONITION = Metanorma::Document::Components::MultiParagraph::AdmonitionBlock

        # What a clause copied as the abstract keeps.
        COPIED = [
          PARAGRAPH, Metanorma::Document::Components::Lists::OrderedList,
          Metanorma::Document::Components::Lists::UnorderedList
        ].freeze

        # Participant paragraphs carry their role in @type.
        ROLES = { "officeholder" => :officeholder,
                  "emeritus_sign" => :emeritus,
                  "officemember" => :officemember,
                  "officeorgmember" => :officemember,
                  "officeorgrepmember" => :officemember,
                  "officeorgrepmemberhdr" => :officemember }.freeze
        MEMBERS = %w[officemember officeorgmember].freeze
        # The rows of representatives, their names at a right tab: the space
        # before and after, and the leader up to the name.
        REPRESENTATIVES = {
          "officeorgrepmemberhdr" => { after: 120, leader: nil },
          "officeorgrepmember" => { before: 120, leader: "dot" },
        }.freeze
        NAME_TAB = 8640

        # +columns+ is called with a clause and a block that renders its run
        # of member names, to set them in columns.
        def initialize(resolver:, context:, inline_renderer:, walker:, columns:)
          super(resolver: resolver, context: context,
                inline_renderer: inline_renderer, walker: walker)
          @columns = columns
        end

        # A section with its title at +level+, subsections one level down.
        def section(node, doc, level: 1, body: :body_text)
          return unless node

          title(node, doc, level)
          children(node, doc, level, body)
        end

        # The paragraphs of a section without its title.
        def content(node, doc, body:, level: 1)
          children(node, doc, level, body) if node
        end

        # A boilerplate statement, whose last paragraph closes it as +last+.
        def statement(node, doc, body:, last:)
          @closing = paragraphs(node).last
          @closing_role = last
          content(node, doc, body: body)
        ensure
          @closing = nil
        end

        # The abstract, its first paragraph led by a bold +label+.
        def abstract(node, doc, label:)
          @lead = label
          content(node, doc, body: :abstract)
        ensure
          @lead = nil
        end

        # The words of a body clause as the abstract: its paragraphs and
        # lists, not what is numbered or laid out with it.
        def abstract_copy(node, doc, label:)
          @copied = COPIED
          abstract(node, doc, label: label)
        ensure
          @copied = nil
        end

        # The clauses of a boilerplate statement.
        def subsections(node)
          if node
            ordered_children(node).select do |child|
              subsection?(child)
            end
          else
            []
          end
        end

        private

        def title(node, doc, level)
          fmt = attribute_value(node,
                                :fmt_title) || attribute_value(node, :title)
          return if fmt.nil? || Array(fmt).empty? ||
            @inline_renderer.heading_body_empty?(fmt)

          para = build_paragraph(level == 1 ? :front_title1 : :front_title2)
          with_bookmark(node, para) do
            @inline_renderer.render_heading(fmt, para)
          end
          doc << para
        end

        def children(node, doc, level, body)
          members = []
          rows = false
          ordered_children(node).each do |child|
            rows = close_rows(rows, child, doc)
            next members << child if member?(child) && !rows

            flush(members, node, doc, body, following: child)
            child(child, doc, level, body)
          end
          flush(members, node, doc, body)
          close_rows(rows, nil, doc)
        end

        # Whether +child+ continues the rows of representatives; a blank line
        # follows the last of them.
        def close_rows(rows, child, doc)
          row = representative?(child, rows)
          doc << Uniword::Builder::ParagraphBuilder.new if rows && !row
          row
        end

        def representative?(child, rows)
          return false unless child.is_a?(PARAGRAPH)

          REPRESENTATIVES.key?(role(child)) ||
            (rows && role(child) == "officeorgmember")
        end

        def ordered_children(node)
          list = []
          each_ordered_element(node) do |type, obj|
            list << obj if type == :element && !title?(obj)
          end
          list
        end

        def paragraphs(node)
          return [] unless node

          ordered_children(node).flat_map do |child|
            next [child] if child.is_a?(PARAGRAPH)

            subsection?(child) ? paragraphs(child) : []
          end
        end

        def title?(obj)
          TITLE_ELEMENTS.any? { |klass| obj.is_a?(klass) }
        end

        def child(obj, doc, level, body)
          return if skipped?(obj)

          # An admonition is also a ParagraphBlock: test it first.
          case obj
          when ADMONITION then admonition(obj, doc)
          when PARAGRAPH then paragraph(obj, doc, body)
          when TabbedRows::TABLE then table(obj, doc, level, body)
          else other(obj, doc, level, body)
          end
        end

        def admonition(obj, doc)
          list = Array(obj.paragraphs)
          (list.empty? ? [obj] : list)
            .each { |p| paragraph(p, doc, :introduction_note) }
        end

        # An admonition is also a paragraph, and no part of a copy.
        def skipped?(obj)
          return false unless @copied

          obj.is_a?(ADMONITION) ||
            !(subsection?(obj) || @copied.any? { |klass| obj.is_a?(klass) })
        end

        def other(obj, doc, level, body)
          return @walker.dispatch(obj, doc) unless subsection?(obj)

          section(obj, doc, level: level + 1, body: body)
        end

        # The tables of the copyright statements print as lines, any other
        # as a table.
        def table(obj, doc, level, body)
          return other(obj, doc, level, body) unless body == :cover_copyright

          rows(obj, doc, body)
        end

        def rows(table, doc, body)
          table_rows(table).each do |row|
            para = build_paragraph(body)
            write_row(row, para)
            doc << para
          end
        end

        def subsection?(obj)
          return false unless obj.is_a?(Lutaml::Model::Serializable)

          keys = obj.class.attributes.keys
          keys.include?(:fmt_title) && keys.intersect?(%i[subsection clause])
        end

        def member?(obj)
          obj.is_a?(PARAGRAPH) && MEMBERS.include?(role(obj))
        end

        def role(paragraph)
          attribute_value(paragraph, :type_attr).to_s
        end

        # A run of member names, followed by a blank line, except before
        # the member emeritus note.
        def flush(members, node, doc, body, following: nil)
          return if members.empty?

          list = members.dup
          members.clear
          @columns.call(node) { list.each { |p| paragraph(p, doc, body) } }
          doc << Uniword::Builder::ParagraphBuilder.new unless
            emeritus?(following)
        end

        def emeritus?(child)
          child.is_a?(PARAGRAPH) && role(child) == "emeritus_sign"
        end

        def paragraph(node, doc, body)
          body = @closing_role if node.equal?(@closing)
          para = role_paragraph(node, body)
          lead_in(para)
          @inline_renderer.render(node, para)
          anchor_paragraph(node, para)
          doc << para
        end

        def role_paragraph(node, body)
          para = build_paragraph(ROLES.fetch(role(node), body))
          # Justification would stretch the lines a forced break ends.
          para.align = "left" unless Array(node.br).empty?
          name_tab(para, REPRESENTATIVES[role(node)])
          para
        end

        def name_tab(para, row)
          return unless row

          para.spacing(**row.slice(:before, :after))
          para << Uniword::Properties::TabStop.new(
            alignment: "right", position: NAME_TAB, leader: row[:leader],
          )
        end

        def lead_in(para)
          return unless @lead

          para << bold_run(@lead)
          @lead = nil
        end

        def bold_run(text)
          bold = Uniword::Wordprocessingml::RunProperties
            .new(bold: Uniword::Properties::Bold.new)
          Uniword::Wordprocessingml::Run.new(text: text, properties: bold)
        end
      end
    end
  end
end
