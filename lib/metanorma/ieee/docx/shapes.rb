# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      # The VML of the white paper drawings, at the positions of the legacy
      # word_ieee_*_wp.html and word_ieee_titlepage_icr.html. Lengths are in
      # points.
      module Shapes
        # [image, left, top, width, height] from the anchoring paragraph.
        WHITE_PAPER_IMAGES = [
          ["wp_image001", -13, -38.3, 77.05, 44.15],
          ["wp_image003", 311.3, -70.95, 181.7, 265.2],
        ].freeze
        ICR_IMAGES = [
          ["wp_image001", 344.25, -71.95, 181.7, 265.2],
          ["wp_image003", -19.4, -59, 77.05, 44.05],
          ["wp_image007", -13, -38.3, 77.05, 44.15],
        ].freeze
        BLUE = "#50c5d8"
        RULE_BLUE = "#00aeef"
        # The picture shape the images are instances of.
        PICTURE_TYPE =
          "<v:shapetype id=\"_x0000_t75\" coordsize=\"21600,21600\" " \
          "o:spt=\"75\" filled=\"f\" stroked=\"f\"/>"
        # Behind the text, and above the bands drawn behind it.
        BAND_DEPTH = -251_650_000
        PICTURE_DEPTH = -251_649_000

        module_function

        # The runs of drawing +name+. The block gives the relationship id of
        # an image.
        def of(name, suffix, &)
          shapes = send(name, suffix, &)
          shapes.map { |shape| "<w:r><w:pict>#{shape}</w:pict></w:r>" }.join
        end

        def cover(suffix, &)
          images = suffix == "_icr" ? ICR_IMAGES : WHITE_PAPER_IMAGES
          first, *rest = images.map { |image| picture(image, suffix, &) }
          [*cover_blocks(suffix), "#{PICTURE_TYPE}#{first}", *rest]
        end

        def cover_blocks(suffix)
          band = if suffix == "_icr"
                   rect("black", [0, 0, 142, 792], "page")
                 else
                   rect("#dfe1df", [0.5, 1, 142, 792], "page")
                 end
          [band, rect(BLUE, [6, 615.9, 112.8, 7.55], "page")]
        end

        # The vertical title of the white paper.
        def sidebar(suffix, &)
          return icr_sidebar if suffix == "_icr"

          kind = suffix == "_icap" ? "IEEE SA ICAP" : "IEEE SA"
          [textbox([20.15, 176.85, 122.4, 415.65], "Sidebar",
                   [kind, "WHITE PAPER"], vertical: true)]
        end

        def icr_sidebar
          [textbox([36, 69.5, 77, 525.1], "Sidebar",
                   ["INDUSTRY CONNECTIONS REPORT"], vertical: true)]
        end

        # The logo and address at the foot of the cover.
        def cover_foot(suffix, &)
          size = suffix == "_icr" ? [71, 20.6] : [66.6, 19.55]
          logo = picture(["wp_image008", 43.6, 743.2, *size], suffix,
                         relative: "page", &)
          [logo, textbox([172, 749.75, 260, 14], "BodyText",
                         [Cover::ADDRESS], size: 16)]
        end

        def toc_sidebar(_suffix)
          [rect("#231f20", [0, 0, 152.8, 792], "page"),
           rect(RULE_BLUE, [1.15, 714, 107.8, 7.15], "page"),
           textbox([31.3, 40, 65.4, 668], "TOCSideBar",
                   ["TABLE OF CONTENTS"], vertical: true)]
        end

        def back_cover(_suffix)
          [rect("#e0e2e0", [0, 0, 141.85, 792], "page")]
        end

        # A rule in the line of text.
        def blue_rule(_suffix)
          ["<v:rect style=\"width:162pt;height:8pt\" " \
           "fillcolor=\"#{RULE_BLUE}\" stroked=\"f\"/>"]
        end

        def position(left, top, width, height, relative)
          "position:absolute;margin-left:#{left}pt;margin-top:#{top}pt;" \
            "width:#{width}pt;height:#{height}pt;" \
            "mso-position-horizontal-relative:#{relative};" \
            "mso-position-vertical-relative:#{relative}"
        end

        # +box+ is [left, top, width, height].
        def rect(colour, box, relative)
          style = "#{position(*box, relative)};z-index:#{BAND_DEPTH}"
          "<v:rect style=\"#{style}\" fillcolor=\"#{colour}\" " \
            "stroked=\"f\"/>"
        end

        def picture(image, suffix, relative: "text")
          name, *box = image
          id = yield "#{name}#{suffix}"
          style = "#{position(*box, relative)};z-index:#{PICTURE_DEPTH}"
          "<v:shape type=\"#_x0000_t75\" style=\"#{style}\" " \
            "filled=\"f\" stroked=\"f\">" \
            "<v:imagedata r:id=\"#{id}\" o:title=\"#{name}\"/></v:shape>"
        end

        def textbox(box, style, lines, vertical: false, size: nil)
          flow = if vertical
                   " style=\"layout-flow:vertical;" \
                     "mso-layout-flow-alt:bottom-to-top\""
                 end
          "<v:shape type=\"#_x0000_t202\" " \
            "style=\"#{position(*box, 'page')};z-index:251670000\" " \
            "filled=\"f\" stroked=\"f\"><v:textbox#{flow} inset=\"0,0,0,0\">" \
            "<w:txbxContent>#{paragraphs(style, lines, size)}" \
            "</w:txbxContent></v:textbox></v:shape>"
        end

        def paragraphs(style, lines, size)
          run = size && "<w:rPr><w:sz w:val=\"#{size}\"/></w:rPr>"
          lines.map do |line|
            "<w:p><w:pPr><w:pStyle w:val=\"#{style}\"/>" \
              "<w:spacing w:before=\"0\" w:after=\"0\"/></w:pPr>" \
              "<w:r>#{run}<w:t xml:space=\"preserve\">" \
              "#{Ooxml.escape(line)}</w:t></w:r></w:p>"
          end.join
        end
      end
    end
  end
end
