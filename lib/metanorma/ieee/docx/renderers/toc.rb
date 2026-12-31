# frozen_string_literal: true

require_relative "caption_lists"

module Metanorma
  module Ieee
    module Docx
      module Renderers
        # The table of contents, refreshed from the IEEE heading styles. It
        # lists the body and annex headings, not the front matter, followed
        # by the lists of figures and tables.
        class Toc < Metanorma::Iso::Docx::TocBuilder
          include CaptionLists

          # White papers indent the contents past the sidebar.
          WHITE_PAPER_INDENT = 2610
          # The heading style name of each level, and of the annex titles.
          HEADINGS = { standard: "IEEEStds Level %d Header",
                       whitepaper: "heading %d" }.freeze

          # +ieee+ holds the layout, the document's metadata, and style_name,
          # which gives the name of a template style.
          def initialize(resolver, inline_renderer, context, **ieee)
            super(resolver, inline_renderer, context)
            @layout, @meta, @style_name =
              ieee.values_at(:layout, :meta, :style_name)
          end

          # Gives the headings and captions their ToC bookmarks.
          def register(model)
            collect_entries(model)
            register_captions
          end

          def render(model, doc)
            super
            render_caption_lists(doc)
          end

          private

          def render_toc_heading(model, doc)
            return super unless @layout.whitepaper?

            para = Uniword::Builder::ParagraphBuilder.new
            para << Artwork.marker(:toc_sidebar)
            doc << para
          end

          def add_preface_entries(_entries, _preface); end

          def add_clause_entries(entries, clause, level)
            super if level <= @meta[:toc_levels]
          end

          def add_annex_entry(entries, annex)
            super
            section_children(annex)
              .each { |clause| add_clause_entries(entries, clause, 2) }
          end

          def render_toc_entry(entry, doc, **)
            super
            indent(doc.model.body.paragraphs.last) if @layout.whitepaper?
          end

          # Clears the stylesheet's left tab, which the indented entries
          # would stop at without a leader.
          def indent(para)
            para.properties.indentation =
              Uniword::Properties::Indentation.new(left: WHITE_PAPER_INDENT)
            para.properties.tabs = Uniword::Properties::Tabs.new(
              tab_stops: [tab_stop("clear", 3119),
                          tab_stop("right", @layout.text_width, "dot")],
            )
          end

          def tab_stop(alignment, position, leader = nil)
            Uniword::Properties::TabStop.new(
              alignment: alignment, position: position, leader: leader,
            )
          end

          def instr_text_run(text)
            return super unless text == TOC_FIELD_INSTRUCTION

            super(" TOC \\h \\z \\t \"#{heading_styles}\" ")
          end

          def heading_styles
            levels = (1..@meta[:toc_levels]).to_a
            headings = levels.map do |level|
              "#{heading_style(level)},#{level}"
            end
            annexes = levels.drop(1)
              .map { |level| "IEEEStds Annex Heading #{level},#{level}" }
            [*headings, "IEEEStds Annex,1", *annexes].join(",")
          end

          def heading_style(level)
            return "IEEESectionHeader" if @layout.whitepaper? && level == 1

            format(HEADINGS.fetch(@layout.name), level)
          end
        end
      end
    end
  end
end
