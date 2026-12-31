# frozen_string_literal: true

require "cgi"

module Metanorma
  module Ieee
    module Docx
      # The IEEE title page, following word_ieee_titlepage.html (standards)
      # and word_ieee_titlepage_wp.html (white papers).
      class Cover
        ADDRESS = "3 Park Avenue | New York, NY 10016-5997 | USA"

        def initialize(writer, meta)
          @writer = writer
          @meta = meta
        end

        def render(whitepaper:)
          whitepaper ? white_paper : standard
        end

        private

        def line(key, text)
          @writer.paragraph(key, text)
        end

        def value(key)
          @writer.plain(@meta[key])
        end

        def standard
          designation
          line(:cover_title, title)
          amendment
          committee
          approval
          trial_use
        end

        def designation
          return if @meta[:unpublished]

          line(:cover_designation,
               "IEEE Std #{value(:docnumeric)}™-#{value(:docyear)}")
        end

        def title
          return published_title unless @meta[:unpublished]

          draft = "/D#{value(:draft)}" if @meta[:draft]
          "P#{value(:docnumeric)}™#{draft}\n#{doctitle}"
        end

        def published_title
          doctitle.start_with?("IEEE ") ? doctitle : "IEEE #{doctitle}"
        end

        # The printed title statement, or the title where there is none.
        def doctitle
          statement = value(:title_statement)
          statement.empty? ? value(:full_doctitle) : statement
        end

        # The title statement already names the amendment or corrigendum.
        def amendment
          return unless value(:title_statement).empty?

          parts = [@meta[:amd] && "Amendment #{value(:amd)}",
                   @meta[:corr] && "Corrigenda #{value(:corr)}"].compact
          line(:cover_bold, parts.join(" ")) unless parts.empty?
        end

        def committee
          line(:cover_line, "Developed by the")
          line(:cover_line, "")
          line(:cover_bold, value(:technical_committee))
          line(:cover_line, "of the")
          line(:cover_bold, "IEEE #{value(:society)}")
          2.times { line(:cover_line, "") }
        end

        def approval
          line(:cover_line, "Approved #{approved_date}")
          line(:cover_line, "")
          line(:cover_bold, "IEEE SA Standards Board")
          return unless @meta[:coverpage_statement]

          line(:cover_line, "")
          line(:cover_line, value(:coverpage_statement))
        end

        def approved_date
          return value(:issueddate) unless @meta[:ieee_sasb_approveddate]

          value(:ieee_sasb_approveddate)
        end

        def trial_use
          return unless @meta[:trial_use]

          @meta[:feedback_endeddate] and
            line(:cover_line, "Comments due: #{value(:feedback_endeddate)}")
          @meta[:obsoleteddate] and
            line(:cover_line, "Expires: #{value(:obsoleteddate)}")
        end

        def white_paper
          @writer.art(:cover, images)
          @writer.blank(3)
          @writer.art(:sidebar, images)
          @writer.blank(5)
          white_paper_title
          @writer.art(:cover_foot, images)
        end

        def white_paper_title
          line(:cover_program, value(:program)) if @meta[:program]
          @writer.blank
          line(:cover_title, value(:doctitle))
          @writer.blank(2)
          authors
        end

        # The legacy image set of the kind of white paper.
        def images
          case @meta[:docsubtype]
          when "Industry Connection Report" then "_icr"
          when "ICAP" then "_icap"
          else ""
          end
        end

        # The heading stays on the cover of a document naming no authors.
        def authors
          line(:cover_authored, "Authored by")
          line(:cover_authored, "")
          @meta[:authors_affiliations]&.each do |affiliation, names|
            names.each do |name|
              line(:cover_author, @writer.plain(name))
              line(:cover_author, @writer.plain(affiliation))
            end
          end
        end
      end
    end
  end
end
