# frozen_string_literal: true

require "zip"
require "nokogiri"
require_relative "section_settings"
require_relative "artwork"

module Metanorma
  module Ieee
    module Docx
      # What Uniword does not write is added to the saved DOCX: section
      # settings, numbering instances, drawings, comment ranges in headings
      # and the unnumbered footnote.
      class Finisher
        # The custom mark of the feedback footnote, which prints nothing.
        NO_MARK = "\u{200C}"

        def initialize(layout:, lists:, comments: {}, unmarked_footnote: nil)
          @layout = layout
          @lists = lists
          @comments = comments
          @unmarked_footnote = unmarked_footnote
        end

        def finish(path)
          Zip::File.open(path) do |zip|
            edit(zip, "word/document.xml") { |xml| finish_document(zip, xml) }
            unless @lists.empty?
              edit(zip, "word/numbering.xml") { |xml| @lists.apply(xml) }
            end
            unmarked_footnotes(zip) if @unmarked_footnote
          end
        end

        private

        def finish_document(zip, xml)
          SectionSettings.apply(xml, line_numbers: !@layout.whitepaper?)
          Artwork.apply(zip, xml, whitepaper: @layout.whitepaper?)
          CommentMarks.apply(xml, @comments)
          unmarked_reference(xml) if @unmarked_footnote
        end

        def edit(zip, part)
          xml = Nokogiri::XML(zip.read(part), &:huge)
          yield xml
          zip.get_output_stream(part) do |out|
            out.write(xml.to_xml(save_with:
                                 Nokogiri::XML::Node::SaveOptions::AS_XML))
          end
        end

        # A footnote with a custom mark takes no number from the others.
        def unmarked_reference(xml)
          path = "//w:footnoteReference[@w:id='#{@unmarked_footnote}']"
          reference = xml.at_xpath(path, "w" => Template::W) or return
          reference["w:customMarkFollows"] = "1"
          reference.add_next_sibling("<w:t>#{NO_MARK}</w:t>")
        end

        def unmarked_footnotes(zip)
          edit(zip, "word/footnotes.xml") do |xml|
            path = "//w:footnote[@w:id='#{@unmarked_footnote}']"
            note = xml.at_xpath(path, "w" => Template::W) or next
            note.xpath(".//w:r[w:footnoteRef]", "w" => Template::W)
              .each(&:remove)
            note.xpath("./w:p/w:pPr", "w" => Template::W).each do |properties|
              first = properties.parent.children.first
              first.add_previous_sibling(properties) unless first == properties
            end
          end
        end
      end
    end
  end
end
