# frozen_string_literal: true

require "zip"
require "nokogiri"

module IsoDoc
  module Ieee
    module Docx
      # IEEE drafts number their lines. Uniword has no line numbering, so it
      # is added to the section properties of the saved DOCX.
      module LineNumbers
        # Elements of w:sectPr that the schema puts before w:lnNumType.
        BEFORE = %w[headerReference footerReference footnotePr endnotePr type
                    pgSz pgMar paperSrc pgBorders].freeze

        module_function

        def add(path)
          Zip::File.open(path) do |zip|
            xml = Nokogiri::XML(zip.read("word/document.xml"), &:huge)
            number(xml)
            zip.get_output_stream("word/document.xml") do |out|
              out.write(xml.to_xml(save_with: Nokogiri::XML::Node::SaveOptions::AS_XML))
            end
          end
        end

        def number(xml)
          xml.xpath("//w:sectPr", "w" => Template::W).each do |section|
            node = line_numbering(xml, section.namespace)
            previous = section.element_children
              .select { |child| BEFORE.include?(child.name) }.last
            next previous.add_next_sibling(node) if previous

            section.prepend_child(node)
          end
        end

        def line_numbering(xml, namespace)
          node = xml.create_element("lnNumType")
          node.namespace = namespace
          node["w:countBy"] = "1"
          node["w:restart"] = "continuous"
          node
        end
      end
    end
  end
end
