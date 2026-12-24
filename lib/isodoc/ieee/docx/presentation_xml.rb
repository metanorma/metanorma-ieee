# frozen_string_literal: true

require "moxml"
require_relative "comment_marks"

module IsoDoc
  module Ieee
    module Docx
      # Adjusts IEEE Presentation XML to what the ISO document model reads,
      # and to what IEEE's Word design prints.
      module PresentationXml
        DESIGNATIONS = %w[preferred admitted deprecates].freeze
        # A definition that opens with the term itself.
        # Elements whose text the model does not read.
        BLOCKS = %w[clause annex sections preface terms definitions references
                    ul ol dl table figure].freeze
        HEADED = "./*[local-name()='fmt-definition']" \
                 "/*/*[local-name()='semx'][@element='preferred']"
        STEPS = %i[move_abstract single_term_headings link_comments
                   trim_forced_breaks split_header_cells separate_footnotes
                   drop_printed_footnotes].freeze

        module_function

        def adjust(source)
          xml = Moxml.new.parse(source, strict: false)
          changed = STEPS.flat_map { |step| send(step, xml).to_a }
          changed.empty? ? source : xml.to_xml
        end

        def all(xml, path)
          xml.xpath(path.gsub(/(?<=\/)([a-z][\w-]*)/i,
                              "*[local-name()='\\1']"))
        end

        # White papers carry the abstract among the body sections, which the
        # ISO model does not read there.
        def move_abstract(xml)
          abstract = xml.at(child("sections", "abstract")) or return []
          preface = xml.at("/*/*[local-name()='preface']") || add_preface(xml)
          [preface.add_child(abstract)]
        end

        def add_preface(xml)
          sections = xml.at("/*/*[local-name()='sections']")
          preface = xml.create_element("preface")
          preface.namespace = sections.namespace
          sections.add_previous_sibling(preface)
          preface
        end

        # IEEE Presentation XML opens a term's definition with the term and
        # its synonyms, so the separate designations would print them twice.
        def single_term_headings(xml)
          terms = xml.xpath("//*[local-name()='term']")
            .select { |term| term.at_xpath(HEADED) }
          terms.each { |term| remove_designations(term) }
        end

        def child(parent, name)
          "/*/*[local-name()='#{parent}']/*[local-name()='#{name}']"
        end

        def remove_designations(term)
          DESIGNATIONS.each do |name|
            term.xpath("./*[local-name()='#{name}' or " \
                       "local-name()='fmt-#{name}']").each(&:remove)
          end
        end

        # A comment's range marks name its formatted body; the comment is
        # known by the id of its annotation. Uniword cannot add the marks to
        # a paragraph, so text stands for them until the DOCX is saved.
        def link_comments(xml)
          annotations = comment_bodies(xml)
          marks = all(xml, "//fmt-annotation-start | //fmt-annotation-end")
            .select { |mark| annotations[mark["target"]] }
          marks.each { |mark| link_mark(mark, annotations[mark["target"]]) }
        end

        def link_mark(mark, annotation)
          edge = mark.name.delete_prefix("fmt-annotation-")
          text = mark.document
            .create_text(CommentMarks.marker(edge, annotation))
          return mark.replace(text) unless BLOCKS.include?(mark.parent.name)

          move_into_text(mark, edge, text)
        end

        # A mark between blocks opens the next paragraph, or closes the one
        # before it.
        def move_into_text(mark, edge, text)
          axis = edge == "start" ? "following" : "preceding"
          block = mark.at_xpath("#{axis}::*[local-name()='p' or " \
                                "local-name()='fmt-title'][1]")
          mark.remove
          return unless block

          first = block.first_child
          return block.add_child(text) if edge == "end" || !first

          first.add_previous_sibling(text)
        end

        def comment_bodies(xml)
          all(xml, "//fmt-annotation-body").to_h do |body|
            semx = body.at_xpath("./*[@element='annotation']")
            [body["id"], semx && semx["source"]]
          end
        end

        # The boilerplate breaks its lines with br, and the source newline
        # after it would print as a leading space.
        def trim_forced_breaks(xml)
          texts = all(xml, "//boilerplate//br").filter_map(&:next_sibling)
            .select { |node| node.text? && node.text.match?(/\A\s/) }
          texts.each { |node| node.content = node.text.lstrip }
        end

        # A row header breaks into its head and subheads at each br.
        def split_header_cells(xml)
          cells = all(xml, "//tbody//th | //tfoot//th")
            .select { |th| th.at_xpath("./*[local-name()='br']") }
          cells.each { |th| paragraphs_at_breaks(th) }
        end

        def paragraphs_at_breaks(cell)
          lines = cell.children.slice_when { |node, _| node.name == "br" }
          paragraphs = lines.map { |nodes| paragraph_of(cell, nodes) }
          cell.children.remove
          paragraphs.each { |paragraph| cell.add_child(paragraph) }
        end

        def paragraph_of(cell, nodes)
          paragraph = cell.document.create_element("p")
          paragraph.namespace = cell.namespace
          nodes.reject { |node| node.name == "br" }
            .each { |node| paragraph.add_child(node) }
          paragraph
        end

        # Two footnote references in a row are printed "1, 2".
        def separate_footnotes(xml)
          pairs = all(xml, "//fn").select do |note|
            following = note.next_sibling
            following && following.name == "fn"
          end
          pairs.each { |note| note.add_next_sibling(separator(note)) }
        end

        def separator(note)
          sup = note.document.create_element("sup")
          sup.namespace = note.namespace
          sup.content = ", "
          sup
        end

        # A bibliography entry prints its availability notes as its
        # footnotes, not after itself as well.
        def drop_printed_footnotes(xml)
          notes = all(xml, "//bibitem/note[@type='Availability']")
            .select { |note| printed?(note) }
          notes.each(&:remove)
        end

        # Whether a footnote of the entry says all the note does. It copies a
        # link's text, not where the link leads, which it must spell out.
        def printed?(note)
          targets = note.xpath(".//*[local-name()='link']/@target").map(&:value)
          footnotes = note.parent.xpath("./*[local-name()='formattedref']" \
                                        "//*[local-name()='fn']")
          footnotes.any? do |fn|
            text = words(fn.xpath("./*[local-name()='p']"))
            text == words(note) && targets.all? { |t| text.include?(t) }
          end
        end

        def words(node)
          node.text.split.join(" ")
        end
      end
    end
  end
end
