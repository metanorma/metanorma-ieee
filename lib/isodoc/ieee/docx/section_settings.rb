# frozen_string_literal: true

require "zip"
require "nokogiri"

module IsoDoc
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

        def add(path, line_numbers:)
          Zip::File.open(path) do |zip|
            xml = Nokogiri::XML(zip.read("word/document.xml"), &:huge)
            xml.xpath("//w:sectPr", "w" => Template::W).each do |section|
              restart_footnotes(section)
              number_lines(section) if line_numbers
            end
            zip.get_output_stream("word/document.xml") do |out|
              out.write(serialize(xml))
            end
          end
        end

        def serialize(xml)
          xml.to_xml(save_with: Nokogiri::XML::Node::SaveOptions::AS_XML)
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
          lines["w:restart"] = "continuous"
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
