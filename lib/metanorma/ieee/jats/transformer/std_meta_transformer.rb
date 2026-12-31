# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds the IEEE `<std-meta>` front-matter metadata block from
        # the typed document model: identifiers, titles, participants,
        # ISBNs, publisher, sponsor, approval, permissions, abstract
        # and counts.
        class StdMetaTransformer < Base
          def transform(source)
            ModelBuilder.std_meta do |meta|
              add_identity_metadata(meta, source)
              add_document_metadata(meta, source)
            end
          end

          def add_identity_metadata(meta, source)
            add_std_id(meta, source)
            add_designations(meta, source)
            add_xplore_ids(meta, source)
            add_product_nums(meta, source)
            add_ics(meta, source)
            add_title_group(meta, source)
            add_contrib_groups(meta, source)
            add_isbns(meta, source)
          end

          def add_document_metadata(meta, source)
            add_publisher(meta, source)
            add_sponsor(meta, source)
            add_pub_date(meta, source)
            add_approval(meta, source)
            add_reaffirm_date(meta, source)
            add_supplementary_material(meta, source)
            add_permissions(meta, source)
            add_abstract(meta, source)
            add_counts(meta, source)
          end

          def contrib_group_transformer
            @contrib_group_transformer ||=
              context.build(ContribGroupTransformer)
          end

          private

          def add_std_id(meta, source)
            value = semantic_value(source, "std_id_doi")
            meta.std_id ModelBuilder.std_id(content: value)
          end

          def add_designations(meta, source)
            full = designation_full(source)
            number = std_num(full)
            meta.std_designation designation("full", full)
            meta.std_designation designation("full-tm", trademark(full))
            meta.std_designation designation("std-num", number)
            meta.std_designation designation("std-num-tm", trademark(number))
            meta.std_designation designation("norm", "")
          end

          def designation(content_type, content)
            ModelBuilder.std_designation(content_type: content_type,
                                         content: content)
          end

          def designation_full(source)
            identifier = source.doc_identifier(type: "IEEE")
            identifier ? identifier.content.to_s : ""
          end

          # Insert the trademark sign between the standard number and
          # its approval year: "IEEE Std 1127-2014" → "IEEE Std 1127™-2014".
          def trademark(value)
            value.to_s.sub(/(\d)(-\d{4})\z/, "\\1™\\2")
          end

          # "IEEE Std 1127-2014" → "1127-2014".
          def std_num(value)
            value.to_s.sub(/\A\D*/, "")
          end

          def add_xplore_ids(meta, source)
            meta.xplore_article_id ModelBuilder.xplore_article_id(
              semantic_value(source, "xplore_article_id"),
            )
            issue = semantic_value(source, "xplore_issue")
            meta.xplore_issue ModelBuilder.xplore_issue(issue) if issue
            meta.xplore_pub_id ModelBuilder.xplore_pub_id(
              semantic_value(source, "xplore_pub_id"),
            )
          end

          def add_product_nums(meta, source)
            add_product_num(meta, source, "online", "PDF")
            add_product_num(meta, source, "print", "print")
          end

          def add_product_num(meta, source, publication_format, scope)
            identifier = source.doc_identifier(type: "IEEE", scope: scope)
            return unless identifier

            meta.product_num ModelBuilder.product_num(
              publication_format: publication_format,
              content: identifier.content,
            )
          end

          def add_ics(meta, source)
            Array(source.ext&.ics).each do |entry|
              meta.ics ModelBuilder.ics(code: entry.code, desc: entry.text)
            end
          end

          def add_title_group(meta, source)
            main = source.title_text("main")
            intro = presence(source.title_text("intro"))
            meta.std_title_group ModelBuilder.std_title_group(
              intro_title: intro,
              main_title: main,
              full_title: main,
              alt_titles: alt_titles(source),
            )
          end

          def alt_titles(source)
            relation = source.relations.find { |r| r.type == "updates" }
            relation ? [revision_alt_title(relation)] : []
          end

          def revision_alt_title(relation)
            identifier = Array(relation.bibitem&.docidentifier).first
            identifier_text = identifier ? identifier.content.to_s : ""
            ModelBuilder.alt_title do |alt|
              alt.related_article ModelBuilder.related_article(
                related_article_type: "revision-of",
                content: [
                  "(Revision of ",
                  ModelBuilder.std_identifier(identifier_text),
                  ")",
                ],
              )
            end
          end

          def add_contrib_groups(meta, source)
            contrib_group_transformer.transform(source).each do |group|
              meta.contrib_group group
            end
          end

          def add_isbns(meta, source)
            add_isbn(meta, source, "online", "PDF")
            add_isbn(meta, source, "print", "print")
          end

          def add_isbn(meta, source, publication_format, scope)
            identifier = source.doc_identifier(type: "ISBN", scope: scope)
            return unless identifier

            meta.isbn ModelBuilder.isbn(publication_format: publication_format,
                                        value: identifier.content)
          end

          def add_publisher(meta, source)
            clause = feedback_clauses(source).first
            para = clause && Array(clause.paragraphs).first
            return unless para

            name, loc = br_split(para)
            meta.publisher ModelBuilder.publisher(name: presence(name),
                                                  loc: presence(loc))
          end

          def feedback_clauses(source)
            statements = Array(source.boilerplate&.feedback_statement)
            statements.flat_map do |statement|
              subsections = Array(statement.subsection)
              subsections.empty? ? [statement] : subsections
            end
          end

          def br_split(para)
            chunks = split_on_break(para)
            [clean(Array(chunks[0]).join), clean(Array(chunks[1]).join)]
          end

          def split_on_break(para)
            chunks = [[]]
            para.each_mixed_content do |node|
              add_chunk(chunks, node)
            end
            chunks
          end

          def add_chunk(chunks, node)
            if node.is_a?(Metanorma::Document::Components::Inline::BrElement)
              chunks << []
            else
              chunks.last << node_text(node)
            end
          end

          def node_text(node)
            return node if node.is_a?(String)

            RenderedTextExtractor.text_of(node)
          end

          def clean(text)
            text.gsub(/\s+/, " ").strip
          end

          def add_sponsor(meta, source)
            organization = source.authorizer_organization
            committee = presence(source.subdivision_name(organization,
                                                         "Committee"))
            society = presence(source.subdivision_name(organization,
                                                       "Society"))
            return if committee.nil? && society.nil?

            meta.std_sponsor ModelBuilder.std_sponsor(committee: committee,
                                                      society: society)
          end

          def add_pub_date(meta, source)
            date = source.date("published")
            return unless date

            iso = source.date_iso(date)
            return if iso.to_s.empty?

            meta.pub_date ModelBuilder.pub_date(iso_8601_date: iso)
          end

          def add_approval(meta, source)
            date = source.date("issued")
            return unless date

            iso = source.date_iso(date)
            return if iso.to_s.empty?

            meta.approval ModelBuilder.approval(iso_8601_date: iso)
          end

          def add_reaffirm_date(meta, source)
            date = source.date("reaffirm")
            return unless date

            iso = source.date_iso(date)
            return if iso.to_s.empty?

            meta.reaffirm_date ModelBuilder.reaffirm_date(iso_8601_date: iso)
          end

          def add_supplementary_material(meta, source)
            clause = feedback_clauses(source).last
            return unless clause

            paragraphs = Array(clause.paragraphs).map do |para|
              paragraph_transformer.transform(para)
            end
            return if paragraphs.empty?

            meta.supplementary_material ModelBuilder.supplementary_material(
              paragraphs: paragraphs,
            )
          end

          def add_permissions(meta, source)
            clauses = feedback_clauses(source)
            meta.permissions permissions_model(source, clauses)
          end

          def permissions_model(source, clauses)
            ModelBuilder.permissions do |perm|
              add_copyright_statement(perm, clauses)
              add_copyright_year(perm, source)
              add_copyright_holder(perm, source)
              add_license(perm, clauses)
            end
          end

          def add_copyright_statement(perm, clauses)
            clause = clauses[1]
            text = clause && clause_paragraph_text(clause,
                                                   break_sep: "\u2028 ")
            return if text.nil? || text.empty?

            perm.copyright_statement ModelBuilder.copyright_statement(text)
          end

          def clause_paragraph_text(clause, break_sep: " ")
            texts = Array(clause.paragraphs).map do |para|
              paragraph_text(para, break_sep: break_sep)
            end
            texts.reject(&:empty?).join(" ")
          end

          def paragraph_text(para, break_sep: " ")
            parts = []
            para.each_mixed_content do |node|
              parts << part_text(node, break_sep)
            end
            parts.join.gsub(/\s+/, " ").strip
          end

          def part_text(node, break_sep)
            if node.is_a?(Metanorma::Document::Components::Inline::BrElement)
              break_sep
            else
              node_text(node)
            end
          end

          def add_copyright_year(perm, source)
            year = presence(source.copyright_year)
            perm.copyright_year ModelBuilder.copyright_year(year) if year
          end

          def add_copyright_holder(perm, source)
            holder = presence(source.publisher_abbreviation)
            if holder
              perm.copyright_holder ModelBuilder.copyright_holder(holder)
            end
          end

          def add_license(perm, clauses)
            clause = clauses[2]
            text = clause && clause_paragraph_text(clause)
            return if text.nil? || text.empty?

            perm.license ModelBuilder.license(paragraphs: [text])
          end

          def add_abstract(meta, source)
            abstract = source.abstracts.first
            return unless abstract

            paragraphs = RenderedTextExtractor
              .abstract_paragraphs(abstract).map do |text|
                ModelBuilder.paragraph { |para| para.content text }
              end
            return if paragraphs.empty?

            meta.abstract ModelBuilder.abstract(abstract_type: "short",
                                                paragraphs: paragraphs)
          end

          def text_paragraph(node)
            text = RenderedTextExtractor.text_of(node)
            ModelBuilder.paragraph { |para| para.content text }
          end

          # The mnconvert IEEE goldens emit 0 for equation-count and
          # ref-count; keep parity with that output.
          def add_counts(meta, source)
            counts = context.build(DocumentCounter).count(source)
            meta.counts ModelBuilder.counts(
              fig_count: counts[:fig],
              table_count: counts[:table],
              equation_count: 0,
              ref_count: 0,
            )
          end

          def semantic_value(source, attr_name)
            metadata = source.semantic_metadata
            return nil unless metadata

            key = attr_name.to_sym
            return nil unless metadata.class.attributes.key?(key)

            value = metadata.public_send(key)
            value.nil? || value.to_s.empty? ? nil : value.to_s
          end

          def presence(value)
            return nil if value.nil?
            return nil if value.to_s.strip.empty?

            value.to_s
          end
        end
      end
    end
  end
end
