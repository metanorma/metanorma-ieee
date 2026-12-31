# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      # The order of an IEEE document's pages: what the adapter renders, and
      # where its sections break.
      module Flow
        private

        def visit_root(model, doc)
          @context.in_amendment =
            Metanorma::Iso::Docx::AmendmentDoctype.amendment?(model)
          @context.text_width = @layout.text_width
          prepare(model, doc)
          Cover.new(@writer, @meta).render(whitepaper: @layout.whitepaper?)
          lay_out(model, doc)
          @pages.finish(doc)
          style_plain_paragraphs(doc)
        end

        # A draft standard runs its header on the title page too.
        def cover_header?
          !!@meta[:unpublished] && !@layout.whitepaper?
        end

        def lay_out(model, doc)
          @layout.whitepaper? ? white_paper(model, doc) : standard(model, doc)
        end

        def prepare(model, doc)
          @writer = Writer.new(@resolver, doc)
          @pages = PageSetup.new(@layout, cover_header: cover_header?)
          @front = front_matter(doc)
          model.annotation_container and
            @comment_renderer.render(model.annotation_container, doc)
          @toc_builder.register(model)
        end

        def front_matter(doc)
          FrontMatter.new(
            resolver: @resolver, context: @context,
            inline_renderer: @inline_renderer, walker: @walker,
            columns: ->(clause, &block) { in_columns(doc, clause, &block) }
          )
        end

        # Title page; abstract; notices; participants; introduction;
        # contents; the body.
        def standard(model, doc)
          cover_statements(model, doc)
          @pages.close(doc)
          abstract_page(model, doc)
          notices(model, doc)
          participants(model, doc)
          preface(model, doc)
          contents(model, doc)
          body(model, doc)
        end

        # Title page; notices and participants; contents; abstract and
        # body; back cover.
        def white_paper(model, doc)
          @pages.close(doc)
          participants(model, doc)
          notices(model, doc)
          white_paper_copyright(model, doc)
          contents(model, doc)
          preface(model, doc)
          body(model, doc)
          back_cover(doc)
        end

        # Drafts print the copyright and licence statements on the cover.
        def cover_statements(model, doc)
          return unless @meta[:unpublished] && model.boilerplate

          [model.boilerplate.copyright_statement,
           model.boilerplate.license_statement].each do |statements|
            Array(statements).each do |s|
              @front.statement(s, doc, body: :cover_copyright,
                                       last: :cover_copyright_body)
            end
          end
        end

        def abstract_page(model, doc)
          abstract(model, doc)
          @writer.blank
          keywords(doc)
          feedback = Feedback.new(resolver: @resolver, front: @front,
                                  inline_renderer: @inline_renderer)
          @feedback_id =
            feedback.render(model.boilerplate&.feedback_statement, doc)
          doc.page_break
        end

        # A standard without an abstract prints its scope there.
        def abstract(model, doc)
          sections = Array(model.preface&.abstract)
          sections.each do |a|
            @front.abstract(a, doc, label: "Abstract: ")
          end
          return unless sections.empty?

          scope = scope_clause(model.sections&.clause) or return
          unanchored(doc) do
            @front.abstract_copy(scope, doc, label: "Abstract: ")
          end
        end

        def scope_clause(clauses)
          Array(clauses).each do |clause|
            return clause if clause.type == "scope"
            next unless clause.class.attributes.key?(:clause)

            found = scope_clause(clause.clause) and return found
          end
          nil
        end

        # A copy of body text takes none of its bookmarks, which stay with
        # the body.
        def unanchored(doc)
          claimed = @context.claimed_bookmark_names.dup
          before = doc.model.body.paragraphs.size
          yield
          remove_bookmarks(doc.model.body.paragraphs.drop(before))
          @context.claimed_bookmark_names.replace(claimed)
        end

        def remove_bookmarks(paragraphs)
          paragraphs.each do |para|
            para.bookmark_starts.clear
            para.bookmark_ends.clear
          end
        end

        def keywords(doc)
          words = Array(@meta[:keywords]).map { |k| @writer.plain(k) }
          return if words.empty?

          @writer.paragraph(:keywords, words.join(", "),
                            bold_lead: "Keywords: ")
          @writer.blank
          doc
        end

        def legal_sections(model)
          Array(model.boilerplate&.legal_statement)
            .flat_map { |s| @front.subsections(s) }
        end

        def notices(model, doc)
          body = @layout.whitepaper? ? :disclaimer : :body_text
          sections = legal_sections(model).reject { |c| participants?(c) }
          return if sections.empty?

          sections.each { |c| @front.section(c, doc, body: body) }
          end_numbered_page(doc)
        end

        def participants?(clause)
          clause.anchor.to_s == "boilerplate-participants"
        end

        def participants(model, doc)
          section = legal_sections(model).find do |c|
            participants?(c)
          end or return
          # The working group, the balloting group, the Standards Board.
          @balloting = @front.subsections(section)[1]
          @front.section(section, doc)
          end_numbered_page(doc)
        end

        # A standard starts its next pages with a section break, as a page
        # break would leave a numbered line behind.
        def end_numbered_page(doc)
          @layout.whitepaper? ? doc.page_break : @pages.close(doc)
        end

        # Member names in three columns, the balloters in two.
        def in_columns(doc, clause)
          return yield if @layout.whitepaper?

          @pages.close(doc, following: "continuous")
          yield
          @pages.close(doc, columns: clause.equal?(@balloting) ? 2 : 3,
                            following: "continuous")
        end

        def white_paper_copyright(model, doc)
          statements = %i[copyright_statement license_statement
                          feedback_statement]
          statements.each do |name|
            Array(model.boilerplate&.public_send(name)).each do |s|
              @front.content(s, doc, body: :cover_copyright)
            end
          end
          doc.page_break
        end

        def preface(model, doc)
          sections = model.preface ? preface_sections(model.preface) : []
          return if sections.empty?

          sections.each { |s| @front.section(s, doc) }
          doc.page_break
        end

        def preface_sections(node)
          abstract = @layout.whitepaper? ? Array(node.abstract) : []
          clauses = Array(node.clause).reject { |c| c.type == "toc" }
          [*abstract, *Array(node.foreword), node.introduction, *clauses,
           node.acknowledgements].compact
        end

        # The body of a standard, under its title, starts a section of its
        # own, so that the title keeps its space above.
        def contents(model, doc)
          @toc_builder.render(model, doc)
          return doc.page_break if @layout.whitepaper?

          @pages.close(doc)
        end

        def body(model, doc)
          middle_title(model, doc)
          visit_sections(model.sections, doc) if model.sections
          model.annex&.each { |a| dispatch(a, doc) }
          visit_bibliography(model.bibliography, doc) if model.bibliography
          end_matter(model, doc)
        end

        def end_matter(model, doc)
          model.colophon and @colophon_renderer.render(model.colophon, doc)
          model.indexsect and @indexsect_renderer.render(model.indexsect, doc)
        end

        def middle_title(model, doc)
          return unless model.sections

          Array(attribute_value(model.sections, :p)).each do |p|
            para = @writer.builder(:title)
            @inline_renderer.render(p, para)
            doc << para
          end
        end

        def turn(orientation, doc)
          unless orientation && orientation != @pages.orientation
            return doc.page_break
          end

          @pages.turn(doc, orientation)
          @context.text_width = @layout.text_width(orientation)
        end

        def back_cover(doc)
          doc.page_break
          @writer.art(:back_cover)
          @writer.paragraph(:cover_title, "RAISING THE WORLD’S STANDARDS")
          @writer.art(:blue_rule)
          @writer.blank(11)
          ["3 Park Avenue, New York, NY 10016-5997 USA",
           "http://standards.ieee.org",
           "Tel.+1732-981-0060 Fax+1732-562-1571"].each do |line|
            @writer.paragraph(:body_text, line, indent: 2520)
          end
        end

        # As the legacy Word output, a body paragraph without a style takes
        # the IEEE paragraph style.
        def style_plain_paragraphs(doc)
          style = @resolver.paragraph_style(:body_text)
          doc.model.body.paragraphs.each do |para|
            apply_style(para, style) if plain?(para)
          end
        end

        def plain?(para)
          props = para.properties
          return false if props && (props.style || props.section_properties)

          para.runs.any? { |run| !run.text.to_s.empty? }
        end

        def apply_style(para, style)
          para.properties ||=
            Uniword::Wordprocessingml::ParagraphProperties.new
          para.properties.style =
            Uniword::Properties::StyleReference.new(value: style)
        end
      end
    end
  end
end
