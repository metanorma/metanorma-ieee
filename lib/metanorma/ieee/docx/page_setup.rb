# frozen_string_literal: true

require_relative "layout"
require_relative "template"

module Metanorma
  module Ieee
    module Docx
      # Section breaks. Every section has the same header and footer, except
      # a title page without them, and page numbers run on through. A
      # section is portrait unless the document turns its pages.
      class PageSetup
        COLUMN_SPACE = 720

        attr_reader :orientation

        def initialize(layout, cover_header: false)
          @layout = layout
          @start = nil
          @numbered = cover_header
          @orientation = "portrait"
        end

        # Ends the current section, of +columns+ columns; the next one
        # starts as +following+ ("continuous" or "nextPage").
        def close(doc, columns: 1, following: "nextPage")
          para = Uniword::Builder::ParagraphBuilder.new
          para << ""
          model = para.build
          model.properties ||= Uniword::Wordprocessingml::ParagraphProperties.new
          model.properties.section_properties = section(columns)
          doc << model
          @start = following
          @numbered = true
        end

        # Ends the current section; the following pages are +orientation+.
        def turn(doc, orientation)
          close(doc)
          @orientation = orientation
        end

        def finish(doc)
          body = doc.model&.body
          body.section_properties = section(1) if body
        end

        private

        def section(columns)
          sec = page
          sec.columns = columns_of(columns)
          sec.doc_grid = Uniword::Wordprocessingml::DocGrid.new(line_pitch: 360)
          sec.type = section_type if @start
          add_running_parts(sec) if @numbered
          sec
        end

        def page
          sec = Uniword::Wordprocessingml::SectionProperties.new
          sec.page_size = page_size
          sec.page_margins =
            Uniword::Wordprocessingml::PageMargins.new(**@layout.margins)
          sec
        end

        def page_size
          width = @layout.page_width(orientation)
          height = @layout.page_height(orientation)
          size = Uniword::Wordprocessingml::PageSize.new(width: width,
                                                         height: height)
          size.orientation = orientation if orientation == "landscape"
          size
        end

        def section_type
          Uniword::Wordprocessingml::SectionType.new(value: @start)
        end

        def columns_of(number)
          columns = Uniword::Wordprocessingml::Columns.new(space: COLUMN_SPACE)
          columns.num = number if number > 1
          columns
        end

        def add_running_parts(sec)
          sec.header_references << Uniword::Wordprocessingml::HeaderReference.new(
            type: "default", r_id: Template::HEADER_RID,
          )
          sec.footer_references << Uniword::Wordprocessingml::FooterReference.new(
            type: "default", r_id: Template::FOOTER_RID,
          )
        end
      end
    end
  end
end
