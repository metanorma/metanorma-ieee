# frozen_string_literal: true

require "metanorma-iso"
require "metanorma/iso/docx/adapter"
require "metanorma/standoc"
require "moxml"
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
require_relative "lists"
require_relative "feedback"
require_relative "finisher"
require_relative "presentation_xml"
require_relative "running_lines"
require_relative "flow"

module Metanorma
  module Ieee
    module Docx
      # IEEE DOCX output: the ISO adapter for the document body, laid out
      # and styled as IEEE's Word design (the legacy assets in ../html).
      class Adapter < Metanorma::Iso::Docx::Adapter
        include Flow

        COMPONENTS = Metanorma::Document::Components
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
          with_template { super(xml, output_path) }
          finish(output_path)
        end

        def convert_model(*)
          raise NotImplementedError, "IEEE DOCX is converted from XML"
        end

        private

        # Windows cannot delete the template while a reader of it has not
        # let go, which must not fail a conversion already written.
        def with_template
          dir = Dir.mktmpdir("ieee-docx")
          use_template(File.join(dir, "template.docx"))
          yield
        ensure
          FileUtils.remove_entry(dir, true) if dir
        end

        def read(input)
          return input.to_s unless File.exist?(input.to_s)

          File.read(input, encoding: "utf-8")
        end

        def doctype(xml)
          path = %w[bibdata ext doctype].map { |n| "*[local-name()='#{n}']" }
          Moxml.new.parse(xml, strict: false).at("/*/#{path.join('/')}")&.text
        end

        def save_document(model, output_path)
          @lists.register(model)
          super
        end

        def finish(path)
          return if mhtml_output?(path)

          Finisher.new(layout: @layout, lists: @lists,
                       comments: @comment_renderer.comment_id_map,
                       unmarked_footnote: @feedback_id).finish(path)
        end

        # IEEE amendments keep the heading numbers of the source, which
        # number the clauses of the standard they amend.
        def amendment_source_numbers?
          true
        end

        # Parses into the IEEE root model itself: the ISO adapter asks
        # root_class only from metanorma-iso#2120, and released versions
        # read the ISO root, whose preface has no acknowledgements.
        def parse_xml(source)
          xml = PresentationXml.adjust(source.to_s)
          parse_model_with_ordering(root_class, flatten_number_stems(xml))
        end

        def root_class
          Root
        end

        def use_layout(layout)
          @layout = layout
          @stylesheet = layout.stylesheet
          @lists = Lists.new(Numbering.new(@stylesheet.lists))
          @feedback_id = nil
          use_style_mapping
        end

        def use_style_mapping
          @style_mapping = Metanorma::Iso::DocxStyleMapping.new(
            config_path: STYLE_MAPPING,
          )
          use_white_paper_styles if @layout.whitepaper?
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
          @toc_builder = Renderers::Toc.new(
            @resolver, @inline_renderer, @context,
            layout: @layout, meta: @meta, style_name: method(:style_name)
          )
        end

        def style_name(id)
          @stylesheet.styles.fetch(id, { name: id })[:name]
        end

        def build_internal_renderers
          super
          @image_renderer = new_renderer(Renderers::Image)
          @definition_list_renderer = new_renderer(Renderers::DefinitionList)
        end

        def build_registry
          super
          { **list_renderers, **block_renderers }.each do |model, renderer|
            @registry.register(model, renderer)
          end
        end

        # The lists, and the notes numbered as lists.
        def list_renderers
          {
            COMPONENTS::Lists::UnorderedList =>
              new_renderer(Renderers::UnorderedList),
            COMPONENTS::Lists::OrderedList =>
              new_renderer(Renderers::OrderedList, lists: @lists),
            COMPONENTS::Blocks::NoteBlock =>
              new_renderer(Renderers::Note, lists: @lists),
          }
        end

        def block_renderers
          {
            Metanorma::Iso::Document::Terms::IsoTerm =>
              new_renderer(Renderers::Term),
            COMPONENTS::Tables::TableBlock => new_renderer(Renderers::Table),
            COMPONENTS::MultiParagraph::AdmonitionBlock =>
              new_renderer(Renderers::Admonition),
            COMPONENTS::EmptyElements::PageBreakElement =>
              Renderers::PageBreak.new { |to, doc| turn(to, doc) },
          }
        end

        def register_figure(registry)
          registry.register(
            COMPONENTS::AncillaryBlocks::FigureBlock,
            new_renderer(Renderers::Figure, layout: @layout,
                                            image_renderer:
                                              @image_renderer.method(:call)),
          )
        end

        def apply_custom_properties(_model, _doc); end

        def apply_custom_xml(_doc); end
      end
    end
  end
end
