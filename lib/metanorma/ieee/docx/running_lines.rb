# frozen_string_literal: true

module Metanorma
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

          return published_header unless @meta[:unpublished]

          amendment? ? amendment_header : draft_header
        end

        def footer
          lines = ["Copyright © #{copyright_year} IEEE. All rights reserved."]
          lines << UNAPPROVED if @meta[:draft] && !@whitepaper
          lines
        end

        # header_amd.html dates the copyright by the draft, header.html and
        # header_wp.html by the document.
        def copyright_year
          return @meta[:docyear] unless amendment? && !@whitepaper

          @meta[:draft_year] || @meta[:docyear]
        end

        private

        def amendment?
          %w[amendment corrigendum].include?(@meta[:doctype].to_s.downcase)
        end

        # header_amd.html: the draft alone, without the title.
        def amendment_header
          ["IEEE #{draft_header.first}"]
        end

        def published_header
          title = @meta[:full_doctitle].to_s
          title = "IEEE #{title}" unless title.start_with?("IEEE ")
          ["IEEE Std #{@meta[:docnumeric]}-#{@meta[:docyear]}", title]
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
