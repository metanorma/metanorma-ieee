# frozen_string_literal: true

module Metanorma
  module Ieee
    module Html
      # IEEE documents render iso-style: the IEEE root and sections
      # register alongside the shared standoc classes the model uses
      # (exact-class dispatch, OGC pattern).
      class Renderer < Metanorma::Html::StandardRenderer
        include Cover

        # Office-holder lists are written as a header paragraph followed by
        # member paragraphs, with a tab between the columns. They render as
        # one table: the header paragraph is the header row and each member
        # paragraph a body row.
        AffiliationTable = Struct.new(:header, :body)
        AFFILIATION_HEADER = "officeorgrepmemberhdr"
        AFFILIATION_MEMBER = "officeorgrepmember"

        register_render "Metanorma::Ieee::Document::Root",
                        :render_standard_document
        register_render "Metanorma::Ieee::Document::Sections::IeeeSections",
                        :render_sections
        register_render "Metanorma::Standoc::Document::Sections::Preface",
                        :render_preface
        register_render "Metanorma::Standoc::Document::Sections::ClauseSection",
                        :render_standard_section
        register_render "Metanorma::Standoc::Document::Sections::AnnexSection",
                        :render_annex_section
        register_render "Metanorma::Standoc::Document::Sections::ContentSection",
                        :render_standard_section
        register_render "Metanorma::Standoc::Document::Sections::TermsSection",
                        :render_terms_section
        register_render "Metanorma::Standoc::Document::Sections::BibliographySection",
                        :render_bibliography
        register_render "Metanorma::Standoc::Document::Sections::DefinitionSection",
                        :render_standard_section
        register_render "Metanorma::Ieee::Html::Renderer::AffiliationTable",
                        :render_affiliation_table

        def render_sections(sections, **_opts)
          children = collect_ordered_children(sections)
          parts = []
          children.each do |node|
            next if node.is_a?(String)
            next if is_title_element?(node, sections)

            parts << (render(node, level: 1) || "")
          end
          parts.join
        end

        def render_ordered_content(section, level = 1)
          group_affiliation_rows(collect_ordered_children(section))
            .filter_map do |node|
            next if node.is_a?(String) || is_title_element?(node, section)
            next if node.is_a?(
              Metanorma::Document::Components::Inline::FmtXrefLabelElement,
            )

            render(node, level: level + 1) || ""
          end.join
        end

        def render_affiliation_table(table, **)
          rows = table.body.map { |member| affiliation_row(member, "td") }
          "<table class=\"affiliation-table\"><thead>" \
            "#{affiliation_row(table.header, 'th')}</thead>" \
            "<tbody>#{rows.join}</tbody></table>"
        end

        private

        # Replaces each header paragraph and the member paragraphs that
        # follow it with one AffiliationTable node.
        def group_affiliation_rows(children)
          children.each_with_object([]) do |node, grouped|
            if affiliation_paragraph?(node, AFFILIATION_HEADER)
              grouped << AffiliationTable.new(node, [])
            elsif affiliation_member_of?(node, grouped.last)
              grouped.last.body << node
            else
              grouped << node
            end
          end
        end

        def affiliation_member_of?(node, previous)
          previous.is_a?(AffiliationTable) &&
            affiliation_paragraph?(node, AFFILIATION_MEMBER)
        end

        def affiliation_paragraph?(node, type)
          para = Metanorma::Document::Components::Paragraphs::ParagraphBlock
          node.is_a?(para) && node.type_attr == type
        end

        def affiliation_row(paragraph, cell_tag)
          cells = [[]]
          walk_ordered(paragraph) do |kind, obj|
            case kind
            when :tab then cells << []
            when :text then cells.last << escape_html(obj)
            when :element then cells.last << (render_inline_element(obj) || "")
            end
          end
          cells = cells.map { |c| "<#{cell_tag}>#{c.join.strip}</#{cell_tag}>" }
          "<tr>#{cells.join}</tr>"
        end
      end
    end
  end
end
