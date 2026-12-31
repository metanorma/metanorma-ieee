# frozen_string_literal: true

require_relative "shapes"

module Metanorma
  module Ieee
    module Docx
      # The drawings of the white paper design, which Uniword does not write.
      # The converter leaves a marker run; the saved DOCX has it replaced by
      # the drawing, with the legacy images added to the package.
      module Artwork
        MARK = "\u{E000}"
        IMAGES = File.join(__dir__, "..", "presentation", "html")
        IMAGE_REL = "http://schemas.openxmlformats.org/officeDocument/2006/" \
                    "relationships/image"
        VML = {
          "v" => "urn:schemas-microsoft-com:vml",
          "o" => "urn:schemas-microsoft-com:office:office",
          "w10" => "urn:schemas-microsoft-com:office:word",
        }.freeze
        # The headings a blue rule runs under.
        RULED = %w[IEEEStdsAnnex Titleofdocument].freeze

        module_function

        # The text that stands for drawing +name+, of image set +suffix+.
        def marker(name, suffix = "")
          "#{MARK}#{name}:#{suffix}#{MARK}"
        end

        # Draws the markers of +xml+, the document of the package +zip+.
        def apply(zip, xml, whitepaper:)
          images = {}
          rule_headings(xml) if whitepaper
          declare_namespaces(xml)
          markers(xml).each { |text| draw(text, images) }
          embed(zip, images) unless images.empty?
        end

        def markers(xml)
          xml.xpath("//w:t", "w" => Template::W)
            .select { |text| text.text.start_with?(MARK) }
        end

        def draw(text, images)
          name, suffix = text.text.delete(MARK).split(":", -1)
          shapes = Shapes.of(name.to_sym, suffix) do |image|
            images[image] ||= "rIdArt#{images.size + 1}"
          end
          text.parent.replace(shapes)
        end

        def declare_namespaces(xml)
          VML.each do |prefix, href|
            next if xml.root.namespaces.key?("xmlns:#{prefix}")

            xml.root.add_namespace_definition(prefix, href)
          end
        end

        # A blue rule under the title and under each annex heading.
        def rule_headings(xml)
          styled = xml.xpath("//w:body/w:p", "w" => Template::W).select do |p|
            RULED.include?(style_of(p))
          end
          last = styled.reject do |p|
            style_of(p.next_element) == style_of(p)
          end
          last.each { |p| p.add_next_sibling(rule_paragraph) }
        end

        def style_of(paragraph)
          paragraph&.at_xpath("./w:pPr/w:pStyle", "w" => Template::W)
            &.[]("w:val")
        end

        def rule_paragraph
          "<w:p><w:r><w:t>#{marker(:blue_rule)}</w:t></w:r></w:p>"
        end

        # The .emz files of the legacy gem are uncompressed metafiles.
        def embed(zip, images)
          images.each_key do |image|
            zip.get_output_stream("word/media/#{image}.emf") do |out|
              out.write(File.binread(File.join(IMAGES, "#{image}.emz")))
            end
          end
          relate(zip, images)
          add_content_type(zip)
        end

        def relate(zip, images)
          rels = images.map do |image, id|
            "<Relationship Id=\"#{id}\" Type=\"#{IMAGE_REL}\" " \
              "Target=\"media/#{image}.emf\"/>"
          end
          rewrite(zip, "word/_rels/document.xml.rels") do |xml|
            xml.sub("</Relationships>", "#{rels.join}</Relationships>")
          end
        end

        def add_content_type(zip)
          type = "<Default Extension=\"emf\" ContentType=\"image/x-emf\"/>"
          rewrite(zip, "[Content_Types].xml") do |xml|
            next xml if xml.include?("Extension=\"emf\"")

            xml.sub("</Types>", "#{type}</Types>")
          end
        end

        def rewrite(zip, part)
          xml = zip.read(part).force_encoding("utf-8")
          changed = yield xml
          zip.get_output_stream(part) { |out| out.write(changed) }
        end
      end
    end
  end
end
