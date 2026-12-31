# frozen_string_literal: true

require_relative "stylesheet"
require_relative "numbering"

module Metanorma
  module Ieee
    module Docx
      # The two IEEE Word designs, standards and white papers: page setup
      # (US Letter, from the legacy @page rules), stylesheets and lists.
      class Layout
        PAGE_WIDTH = 12_240
        PAGE_HEIGHT = 15_840
        # Lists whose label Word generates; elsewhere the text has its own.
        WORD_NUMBERED = { standard: [11, 13, 14, 18, 20, 21].freeze,
                          whitepaper: [13, 22, 23, 24, 27].freeze }.freeze
        # The values the stylesheets' $bodyfont and other variables take.
        FONTS = {
          standard: { bodyfont: '"Times New Roman",serif',
                      headerfont: '"Arial",sans-serif',
                      monospacefont: '"Courier New",monospace',
                      normalfontsize: "12.0pt",
                      footnotefontsize: "11.0pt",
                      smallerfontsize: "10.0pt",
                      monospacefontsize: "10.0pt" }.freeze,
          whitepaper: { bodyfont: '"Calibri",sans-serif',
                        headerfont: '"Arial Black",sans-serif',
                        monospacefont: '"Courier New",monospace',
                        normalfontsize: "11.0pt",
                        footnotefontsize: "7.0pt",
                        smallerfontsize: "10.0pt",
                        monospacefontsize: "10.0pt" }.freeze,
        }.freeze

        attr_reader :name

        def self.for(doctype)
          new(doctype == "whitepaper" ? :whitepaper : :standard)
        end

        def initialize(name)
          @name = name
        end

        def whitepaper?
          name == :whitepaper
        end

        def word_numbered
          WORD_NUMBERED.fetch(name)
        end

        def margins
          side = whitepaper? ? 1080 : 1800
          { top: 1440, right: side, bottom: 1440, left: side,
            header: whitepaper? ? 0 : 720, footer: whitepaper? ? 369 : 720,
            gutter: 0 }
        end

        def page_width(orientation = "portrait")
          orientation == "landscape" ? PAGE_HEIGHT : PAGE_WIDTH
        end

        def page_height(orientation = "portrait")
          orientation == "landscape" ? PAGE_WIDTH : PAGE_HEIGHT
        end

        def text_width(orientation = "portrait")
          page_width(orientation) - margins[:left] - margins[:right]
        end

        def stylesheet
          files = whitepaper? ? %w[wordstyle_wp ieee_wp] : %w[wordstyle ieee]
          paths = files.map do |f|
            File.join(__dir__, "..", "presentation", "html", "#{f}.scss")
          end
          Stylesheet.new(paths, fonts)
        end

        def fonts
          FONTS.fetch(name)
        end
      end
    end
  end
end
