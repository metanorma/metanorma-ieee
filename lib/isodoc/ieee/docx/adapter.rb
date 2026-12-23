# frozen_string_literal: true

require "metanorma-iso"
require "isodoc/iso/docx/adapter"
require "metanorma/standoc"
require "tmpdir"
require "yaml"
require_relative "layout"
require_relative "template"
require_relative "metadata"
require_relative "writer"
require_relative "cover"
require_relative "front_matter"
require_relative "page_setup"
require_relative "renderers"
require_relative "section_settings"
require_relative "presentation_xml"
require_relative "running_lines"

module IsoDoc
  module Ieee
    module Docx
      # IEEE DOCX output: the ISO adapter for the document body, laid out
      # and styled as IEEE's Word design (the legacy assets in ../html).
      class Adapter < IsoDoc::Iso::Docx::Adapter
        class Preface < Metanorma::Iso::Document::Sections::IsoPreface
          attribute :acknowledgements,
                    Metanorma::Standoc::Document::Sections::ContentSection

          xml do
            element "preface"
            ordered
            map_element "acknowledgements", to: :acknowledgements
          end
        end

        class Root < Metanorma::Iso::Document::Root
          attribute :preface, Preface
        end

        STYLE_MAPPING = File.join(__dir__, "style_mapping.yml")

        def initialize(**)
          super(style_mapping_config: STYLE_MAPPING, **)
        end

        def convert(xml_input, output_path)
          xml = read(xml_input)
          @meta = Metadata.of(xml)
          use_layout(Layout.for(doctype(xml)))
          Dir.mktmpdir("ieee-docx") do |dir|
            use_template(File.join(dir, "template.docx"))
            super(xml, output_path)
          end
          finish_sections(output_path)
        end

        def convert_model(*)
          raise NotImplementedError, "IEEE DOCX is converted from XML"
        end

        private

        def read(input)
          return input.to_s unless File.exist?(input.to_s)

          File.read(input, encoding: "utf-8")
        end

        def doctype(xml)
          path = %w[bibdata ext doctype].map { |n| "*[local-name()='#{n}']" }
          Nokogiri::XML(xml, &:huge).at("/*/#{path.join('/')}")&.text
        end

        def finish_sections(path)
          return if mhtml_output?(path)

          SectionSettings.add(path, line_numbers: !@layout.whitepaper?)
        end

        # IEEE amendments keep the heading numbers of the source, which
        # number the clauses of the standard they amend.
        def amendment_source_numbers?
          true
        end

        def parse_xml(source)
          xml = PresentationXml.adjust(source.to_s)
          parse_model_with_ordering(Root, flatten_number_stems(xml))
        end

        def use_layout(layout)
          @layout = layout
          @style_mapping = IsoDoc::Iso::DocxStyleMapping.new(
            config_path: STYLE_MAPPING,
          )
          use_white_paper_styles if layout.whitepaper?
        end

        def use_white_paper_styles
          wp = YAML.load_file(STYLE_MAPPING).fetch("whitepaper")
          %w[paragraph_styles numbering].each do |name|
            @style_mapping.public_send(name)
              .merge!(wp.fetch(name).transform_keys(&:to_sym))
          end
          @style_mapping.auto_numbered_styles
            .replace(wp.fetch("auto_numbered_styles"))
        end

        def use_template(path)
          lines = RunningLines.new(@meta, whitepaper: @layout.whitepaper?)
          @template_path = Template.new(@layout, header: lines.header,
                                                 footer: lines.footer)
            .write(path)
          @template_root = nil
          @template_margins = nil
          @template_references = nil
        end

        def build_top_level_renderers
          super
          @toc_builder = Renderers::Toc.new(@resolver, @inline_renderer,
                                            @context, layout: @layout)
        end

        def build_internal_renderers
          super
          @image_renderer = new_renderer(Renderers::Image)
        end

        def build_registry
          super
          @registry.register(
            Metanorma::Document::Components::Lists::UnorderedList,
            new_renderer(Renderers::UnorderedList),
          )
          @registry.register(
            Metanorma::Document::Components::Tables::TableBlock,
            new_renderer(Renderers::Table),
          )
        end

        def apply_custom_properties(_model, _doc); end

        def apply_custom_xml(_doc); end

        def visit_root(model, doc)
          @context.in_amendment =
            IsoDoc::Iso::Docx::AmendmentDoctype.amendment?(model)
          @context.text_width = @layout.text_width
          prepare(model, doc)
          Cover.new(@writer, @meta).render(whitepaper: @layout.whitepaper?)
          lay_out(model, doc)
          @pages.finish(doc)
          style_plain_paragraphs(doc)
        end

        # A draft standard runs its header on the title page too.
        def cover_header?
          !!@meta[:unpublished] && !@layout.whitepaper?
        end

        def lay_out(model, doc)
          @layout.whitepaper? ? white_paper(model, doc) : standard(model, doc)
        end

        def prepare(model, doc)
          @writer = Writer.new(@resolver, doc)
          @pages = PageSetup.new(@layout, cover_header: cover_header?)
          @front = FrontMatter.new(
            resolver: @resolver, context: @context,
            inline_renderer: @inline_renderer, walker: @walker,
            columns: ->(&block) { in_columns(doc, &block) }
          )
          @balloting_group = false
          model.annotation_container and
            @comment_renderer.render(model.annotation_container, doc)
          @toc_builder.register(model)
        end

        # Title page; abstract; notices; participants; introduction;
        # contents; the body.
        def standard(model, doc)
          cover_statements(model, doc)
          @pages.close(doc)
          abstract_page(model, doc)
          notices(model, doc)
          participants(model, doc)
          preface(model, doc)
          contents(model, doc)
          body(model, doc)
        end

        # Title page; notices and participants; contents; abstract and
        # body; back cover.
        def white_paper(model, doc)
          @pages.close(doc)
          participants(model, doc)
          notices(model, doc)
          white_paper_copyright(model, doc)
          contents(model, doc)
          preface(model, doc)
          body(model, doc)
          back_cover(doc)
        end

        # Drafts print the copyright and licence statements on the cover.
        def cover_statements(model, doc)
          return unless @meta[:unpublished] && model.boilerplate

          [model.boilerplate.copyright_statement,
           model.boilerplate.license_statement].each do |statements|
            Array(statements).each do |s|
              @front.statement(s, doc, body: :cover_copyright,
                                       last: :cover_copyright_body)
            end
          end
        end

        def abstract_page(model, doc)
          abstract = model.preface&.abstract
          Array(abstract).each do |a|
            @front.abstract(a, doc, label: "Abstract: ")
          end
          keywords(doc)
          Array(model.boilerplate&.feedback_statement).each do |s|
            @front.content(s, doc, body: :feedback)
          end
          doc.page_break
        end

        def keywords(doc)
          words = Array(@meta[:keywords]).map { |k| @writer.plain(k) }
          return if words.empty?

          @writer.paragraph(:keywords, words.join(", "),
                            bold_lead: "Keywords: ")
          doc
        end

        def legal_sections(model)
          Array(model.boilerplate&.legal_statement)
            .flat_map { |s| @front.subsections(s) }
        end

        def notices(model, doc)
          body = @layout.whitepaper? ? :disclaimer : :body_text
          sections = legal_sections(model).reject { |c| participants?(c) }
          return if sections.empty?

          sections.each { |c| @front.section(c, doc, body: body) }
          doc.page_break
        end

        def participants?(clause)
          clause.anchor.to_s == "boilerplate-participants"
        end

        def participants(model, doc)
          section = legal_sections(model).find do |c|
            participants?(c)
          end or return
          @balloting_group = @meta[:balloting_group_type] == "entity"
          @front.section(section, doc)
          doc.page_break
        end

        # Member names in three columns, two for an entity ballot.
        def in_columns(doc)
          return yield if @layout.whitepaper?

          @pages.close(doc, following: "continuous")
          yield
          @pages.close(doc, columns: @balloting_group ? 2 : 3,
                            following: "continuous")
        end

        def white_paper_copyright(model, doc)
          statements = %i[copyright_statement license_statement
                          feedback_statement]
          statements.each do |name|
            Array(model.boilerplate&.public_send(name)).each do |s|
              @front.content(s, doc, body: :cover_copyright)
            end
          end
          doc.page_break
        end

        def preface(model, doc)
          sections = model.preface ? preface_sections(model.preface) : []
          return if sections.empty?

          sections.each { |s| @front.section(s, doc) }
          doc.page_break
        end

        def preface_sections(node)
          abstract = @layout.whitepaper? ? Array(node.abstract) : []
          clauses = Array(node.clause).reject { |c| c.type == "toc" }
          [*abstract, *Array(node.foreword), node.introduction, *clauses,
           node.acknowledgements].compact
        end

        def contents(model, doc)
          @toc_builder.render(model, doc)
          doc.page_break
        end

        def body(model, doc)
          middle_title(model, doc)
          visit_sections(model.sections, doc) if model.sections
          model.annex&.each { |a| dispatch(a, doc) }
          visit_bibliography(model.bibliography, doc) if model.bibliography
          end_matter(model, doc)
        end

        def end_matter(model, doc)
          model.colophon and @colophon_renderer.render(model.colophon, doc)
          model.indexsect and @indexsect_renderer.render(model.indexsect, doc)
        end

        def middle_title(model, doc)
          return unless model.sections

          Array(attribute_value(model.sections, :p)).each do |p|
            para = @writer.builder(:title)
            @inline_renderer.render(p, para)
            doc << para
          end
        end

        def back_cover(doc)
          doc.page_break
          @writer.paragraph(:cover_title, "RAISING THE WORLD’S STANDARDS")
          ["3 Park Avenue, New York, NY 10016-5997 USA",
           "http://standards.ieee.org",
           "Tel.+1732-981-0060 Fax+1732-562-1571"].each do |line|
            @writer.paragraph(:body_text, line)
          end
        end

        # As the legacy Word output, a body paragraph without a style takes
        # the IEEE paragraph style.
        def style_plain_paragraphs(doc)
          style = @resolver.paragraph_style(:body_text)
          doc.model.body.paragraphs.each do |para|
            apply_style(para, style) if plain?(para)
          end
        end

        def plain?(para)
          props = para.properties
          return false if props && (props.style || props.section_properties)

          para.runs.any? { |run| !run.text.to_s.empty? }
        end

        def apply_style(para, style)
          para.properties ||=
            Uniword::Wordprocessingml::ParagraphProperties.new
          para.properties.style =
            Uniword::Properties::StyleReference.new(value: style)
        end
      end
    end
  end
end
