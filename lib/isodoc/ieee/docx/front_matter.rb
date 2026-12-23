# frozen_string_literal: true

module IsoDoc
  module Ieee
    module Docx
      # Renders the front matter: the preface sections and the boilerplate
      # statements, which IEEE styles by their place and paragraph type.
      class FrontMatter
        include IsoDoc::Iso::Docx::ModelUtils
        include IsoDoc::Iso::Docx::Renderers::Base

        TITLE_ELEMENTS = [
          Metanorma::Document::Components::Inline::FmtTitleElement,
          Metanorma::Document::Components::Inline::TitleWithAnnotationElement,
          Metanorma::Document::Components::Inline::VariantTitleElement,
          Metanorma::Document::Components::Inline::FmtXrefLabelElement,
        ].select { |k| k }.freeze
        PARAGRAPH = Metanorma::Document::Components::Paragraphs::ParagraphBlock
        ADMONITION = Metanorma::Document::Components::MultiParagraph::AdmonitionBlock

        # Participant paragraphs carry their role in @type.
        ROLES = { "officeholder" => :officeholder,
                  "emeritus_sign" => :emeritus,
                  "officemember" => :officemember,
                  "officeorgmember" => :officemember,
                  "officeorgrepmember" => :officemember,
                  "officeorgrepmemberhdr" => :officemember }.freeze
        MEMBERS = %w[officemember officeorgmember].freeze

        # +columns+ is called with a block that renders a run of member
        # names, to set them in columns.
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
          ordered_children(node).each do |child|
            next members << child if member?(child)

            flush(members, doc, body)
            child(child, doc, level, body)
          end
          flush(members, doc, body)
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
          # An admonition is also a ParagraphBlock: test it first.
          case obj
          when ADMONITION
            list = Array(obj.paragraphs)
            (list.empty? ? [obj] : list)
              .each { |p| paragraph(p, doc, :introduction_note) }
          when PARAGRAPH then paragraph(obj, doc, body)
          else
            return @walker.dispatch(obj, doc) unless subsection?(obj)

            section(obj, doc, level: level + 1, body: body)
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

        def flush(members, doc, body)
          return if members.empty?

          list = members.dup
          members.clear
          @columns.call { list.each { |p| paragraph(p, doc, body) } }
        end

        def paragraph(node, doc, body)
          body = @closing_role if node.equal?(@closing)
          para = build_paragraph(ROLES.fetch(role(node), body))
          lead_in(para)
          @inline_renderer.render(node, para)
          anchor_paragraph(node, para)
          doc << para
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
