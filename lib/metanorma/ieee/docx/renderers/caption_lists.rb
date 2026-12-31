# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      module Renderers
        # The lists of figures and tables: a heading and a TOC field of the
        # caption styles, with its entries linked to the captions.
        module CaptionLists
          STYLES = { "figure" => %i[figure_title figure_title_annex],
                     "table" => %i[table_title table_title_annex] }.freeze

          private

          def register_captions
            @meta[:caption_lists].each do |list|
              list[:entries].each do |entry|
                @context.toc_targets << entry.first
              end
            end
          end

          def render_caption_lists(doc)
            @meta[:caption_lists].each do |list|
              next if list[:entries].empty?

              render_list_title(list, doc)
              render_list(list, doc)
            end
          end

          def render_list_title(list, doc)
            para = Uniword::Builder::ParagraphBuilder.new
            para.style = @resolver.paragraph_style(:contents_title)
            para << list[:title]
            doc << para
          end

          def render_list(list, doc)
            paragraphs = list[:entries].map { |entry| list_entry(*entry) }
            open_list_field(paragraphs.first, list[:type])
            paragraphs.last << field_char_run("end")
            paragraphs.each { |para| doc << para }
          end

          # Puts the field's start ahead of the first entry's runs.
          def open_list_field(para, type)
            names = STYLES.fetch(type)
              .map { |key| @style_name.call(@resolver.paragraph_style(key)) }
              .uniq.map { |name| "#{name},1" }.join(",")
            start = [field_char_run("begin"),
                     instr_text_run(" TOC \\h \\z \\t \"#{names}\" "),
                     field_char_run("separate")]
            prepend_runs(para.model, start)
          end

          def prepend_runs(model, runs)
            model.runs.unshift(*runs)
            at = model.element_order.index { |e| e.name != "pPr" } || 0
            runs.each do
              model.element_order
                .insert(at, Lutaml::Xml::Element.new("Element", "r"))
            end
          end

          def list_entry(id, text)
            para = Uniword::Builder::ParagraphBuilder.new
            para.style = toc_style(1)
            bookmark = Metanorma::Iso::Docx::Context.toc_bookmark_name(id)
            runs = Metanorma::Iso::Docx::TocBuilder::HyperlinkRuns
              .new(bookmark, para)
            runs << text
            append_tab(runs)
            page_reference(runs, bookmark)
            para
          end

          def page_reference(runs, bookmark)
            runs << field_char_run("begin")
            runs << instr_text_run(" PAGEREF #{bookmark} \\h ")
            runs << field_char_run("separate")
            runs << "1"
            runs << field_char_run("end")
          end
        end
      end
    end
  end
end
