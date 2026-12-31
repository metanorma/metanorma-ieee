# frozen_string_literal: true

require "nokogiri"

module Metanorma
  module Ieee
    module Docx
      # Section settings of IEEE's Word design that Uniword does not write:
      # they are added to the section properties of the saved DOCX.
      module SectionSettings
        # The schema order of the children of w:sectPr.
        ORDER = %w[headerReference footerReference footnotePr endnotePr type
                   pgSz pgMar paperSrc pgBorders lnNumType pgNumType cols
                   formProt vAlign noEndnote titlePg textDirection bidi
                   rtlGutter docGrid].freeze

        module_function

        def apply(xml, line_numbers:)
          restarting(xml).each { |section| restart_footnotes(section) }
          return unless line_numbers

          xml.xpath("//w:sectPr", "w" => Template::W)
            .each { |section| number_lines(section) }
        end

        # The sections whose footnotes follow those of an earlier section.
        # Restarting any other changes nothing in Word, while LibreOffice
        # takes each restart for the whole document and can number every
        # footnote 0.
        def restarting(xml)
          footnoted(xml).drop(1)
        end

        # The properties of the sections that hold a footnote.
        def footnoted(xml)
          found = false
          xml.xpath("//w:body/*", "w" => Template::W).filter_map do |block|
            found ||= block.xpath(".//w:footnoteReference",
                                  "w" => Template::W).any?
            section = section_of(block) or next
            holds = found
            found = false
            section if holds
          end
        end

        def section_of(block)
          return block if block.name == "sectPr"

          block.at_xpath("./w:pPr/w:sectPr", "w" => Template::W)
        end

        def restart_footnotes(section)
          footnotes = element(section, "footnotePr")
          restart = element(section, "numRestart")
          restart["w:val"] = "eachSect"
          footnotes.add_child(restart)
          place(section, footnotes)
        end

        def number_lines(section)
          lines = element(section, "lnNumType")
          lines["w:countBy"] = "1"
          lines["w:restart"] = "newPage"
          place(section, lines)
        end

        def element(section, name)
          node = section.document.create_element(name)
          node.namespace = section.namespace
          node
        end

        # Puts +node+ where the schema wants it in the section properties.
        def place(section, node)
          rank = ORDER.index(node.name)
          following = section.element_children
            .find { |child| ORDER.index(child.name).to_i > rank }
          return following.add_previous_sibling(node) if following

          section.add_child(node)
        end
      end
    end
  end
end
