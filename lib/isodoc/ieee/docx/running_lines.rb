# frozen_string_literal: true

module IsoDoc
  module Ieee
    module Docx
      # The running header and footer of header.html (standards) and
      # header_wp.html (white papers).
      class RunningLines
        UNAPPROVED = "This is an unapproved IEEE Standards Draft, " \
                     "subject to change."

        def initialize(meta, whitepaper:)
          text = Writer.new(nil, nil)
          @meta = meta.transform_values do |v|
            v.is_a?(String) ? text.plain(v) : v
          end
          @whitepaper = whitepaper
        end

        def header
          return [] if @whitepaper

          @meta[:unpublished] ? draft_header : published_header
        end

        def footer
          lines = ["Copyright © #{@meta[:docyear]} IEEE. All rights reserved."]
          lines << UNAPPROVED if @meta[:draft] && !@whitepaper
          lines
        end

        private

        def published_header
          ["IEEE Std #{@meta[:docnumeric]}-#{@meta[:docyear]}",
           "IEEE #{@meta[:full_doctitle]}"]
        end

        def draft_header
          draft = @meta[:draft] &&
            "/D#{@meta[:draft]}, #{@meta[:draft_month]} #{@meta[:draft_year]}"
          ["P#{@meta[:docnumeric]}#{draft}", @meta[:full_doctitle].to_s]
        end
      end
    end
  end
end
