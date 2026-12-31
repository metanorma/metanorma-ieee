# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      # Comment ranges that open or close in a heading or caption, where the
      # ISO document model does not read them: a text marker stands for each
      # one, and the saved DOCX has it replaced by the comment range.
      module CommentMarks
        MARK = "\u{E001}"
        PATTERN = /#{MARK}(start|end):([^#{MARK}]*)#{MARK}/

        module_function

        def marker(edge, annotation)
          "#{MARK}#{edge}:#{annotation}#{MARK}"
        end

        # +ids+ maps an annotation id to its comment id.
        def apply(xml, ids)
          texts = xml.xpath("//w:t", "w" => Template::W)
            .select { |text| text.text.include?(MARK) }
          listed, body = texts.partition { |text| contents_entry?(text) }
          paired = paired_edges(body)
          listed.each { |text| replace(text, {}, paired) }
          body.each { |text| replace(text, ids, paired) }
        end

        # The contents list repeats headings, and takes none of their
        # comments.
        def contents_entry?(text)
          text.ancestors.find { |node| node.name == "p" }
            &.at_xpath("./w:pPr/w:pStyle[starts-with(@w:val, 'TOC')]",
                       "w" => Template::W)
        end

        # The annotations whose range both opens and closes.
        def paired_edges(texts)
          marks = texts.flat_map { |text| text.text.scan(PATTERN) }
          marks.group_by(&:last)
            .select { |_, edges| edges.map(&:first).uniq.size == 2 }.keys
        end

        def replace(text, ids, paired)
          run = text.parent
          pieces = text.text.split(PATTERN, -1)
          run.replace(xml_of(run, pieces, ids, paired))
        end

        # +pieces+ alternate text with the edge and id of a marker.
        def xml_of(run, pieces, ids, paired)
          properties = run.at_xpath("./w:rPr", "w" => Template::W).to_s
          first, *marks = pieces
          marks.each_slice(3).reduce(text_run(properties, first)) do |xml, mark|
            edge, annotation, following = mark
            id = ids[annotation]
            xml + range(edge, id, paired.include?(annotation)) +
              text_run(properties, following)
          end
        end

        def text_run(properties, text)
          return "" if text.empty?

          "<w:r>#{properties}<w:t xml:space=\"preserve\">" \
            "#{Ooxml.escape(text)}</w:t></w:r>"
        end

        # A range with one edge only is left out; its reference stays.
        def range(edge, id, paired)
          return "" unless id

          mark = if paired
                   name = edge == "start" ? "Start" : "End"
                   "<w:commentRange#{name} w:id=\"#{id}\"/>"
                 end
          return mark.to_s if edge == "start" && paired

          "#{mark}<w:r><w:commentReference w:id=\"#{id}\"/></w:r>"
        end
      end
    end
  end
end
