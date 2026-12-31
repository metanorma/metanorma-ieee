# frozen_string_literal: true

require "date"

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Builds the IEEE STS v2.0 <std-meta> from the Relaton IEEE
        # bibdata, following the IEEE Std 1127-2013 reference document:
        # title-wrap, std-ident/std-id-group, xplore ids, product-num,
        # isbn, std-sponsor, approval, dates, permissions, keywords,
        # abstract.
        class IeeeMetaTransformer < Base
          MONTHS = %w[
            January February March April May June July August September
            October November December
          ].freeze

          IEEE_ORG_NAME = "The Institute of Electrical and Electronics " \
                          "Engineers, Inc."
          IEEE_SA_BOARD = "IEEE-SA Standards Board"
          IEEE_ADDRESS = "3 Park Avenue, New York, NY 10016-5997, USA"

          def transform(source, counts: nil, participants: nil)
            bibdata = source.bibdata
            return ModelBuilder.std_meta unless bibdata

            ModelBuilder.std_meta do |meta|
              apply_identity(meta, bibdata)
              apply_dates(meta, bibdata, counts)
              apply_relations(meta, bibdata)
              apply_publication(meta, bibdata, participants)
            end
          end

          private

          # ---- reference-order groups -------------------------------

          def apply_identity(meta, bibdata)
            apply_title(meta, bibdata)
            apply_std_ident(meta, bibdata)
            apply_content_language(meta)
            apply_empty_refs(meta)
          end

          def apply_dates(meta, bibdata, counts = nil)
            apply_pub_date(meta, bibdata)
            apply_release_date(meta)
            apply_comm_ref(meta)
            apply_page_count(meta)
            apply_counts(meta, counts)
          end

          def apply_relations(meta, bibdata)
            apply_cross_references(meta, bibdata)
            apply_permissions(meta, bibdata)
            apply_abstract(meta, bibdata)
            apply_keywords(meta, bibdata)
          end

          def apply_publication(meta, bibdata, participants = nil)
            apply_xplore_ids(meta)
            apply_product_numbers(meta, bibdata)
            apply_contrib_groups(meta, participants)
            apply_publisher(meta, bibdata)
            apply_sponsor(meta, bibdata)
            apply_approval(meta, bibdata)
          end

          # ---- title ------------------------------------------------

          def apply_title(meta, bibdata)
            text = title_text(bibdata)
            return unless text

            meta.title_wrap(ModelBuilder.title_wrap(main: text, full: []))
          end

          def title_text(bibdata)
            titles = title_list(bibdata)
            title = titles.find { |item| item.type == "main" } ||
              titles.find { |item| item.type == "title-main" } ||
              titles.first
            title && title_value(title)
          end

          def title_list(bibdata)
            Array(bibdata.title)
          end

          def title_value(title)
            value = title.content.to_s.strip
            value.empty? ? nil : value
          end

          # ---- std-ident --------------------------------------------

          def apply_std_ident(meta, bibdata)
            meta.std_ident = ModelBuilder.std_ident(
              std_ids: std_ids_for(bibdata),
              isbns: isbns_for(bibdata),
            )
          end

          def std_ids_for(bibdata)
            full = primary_identifier(bibdata)
            ids = [ModelBuilder.std_id(std_id_type: "doi")]
            ids.concat(identifier_ids(full)) if full
            ids << ModelBuilder.std_id(std_id_type: "norm")
            ids << full_tm_id(full) if full
            ids
          end

          def identifier_ids(full)
            number = standard_number(full)
            [
              ModelBuilder.std_id(std_id_type: "full", content: full),
              ModelBuilder.std_id(std_id_type: "std-num",
                                  content: number),
              ModelBuilder.std_id(std_id_type: "std-num-tm",
                                  content: trademark(number)),
            ]
          end

          def full_tm_id(full)
            ModelBuilder.std_id(std_id_type: "full-tm",
                                content: trademark(full))
          end

          # Primary IEEE identifier: docidentifier[@type="IEEE"][@primary],
          # else the unscoped IEEE identifier.
          def primary_identifier(bibdata)
            ids = ieee_identifiers(bibdata)
            primary = ids.find(&:primary) ||
              ids.find { |ident| ident.scope.nil? } ||
              ids.first
            text_value(primary&.content)
          end

          def ieee_identifiers(bibdata)
            Array(bibdata.docidentifier).select do |ident|
              ident.type == "IEEE"
            end
          end

          # IEEE 1127-2014 → 1127-2014 (strip the leading label).
          def standard_number(full)
            full.sub(/\A\D+/, "")
          end

          # Insert the trademark marker before the year suffix:
          # 1127-2014 → 1127™-2014; the IEEE Std prefix is preserved.
          def trademark(text)
            text.sub(/(\d)(-\d{4})\z/, '\1™\2')
          end

          def isbns_for(bibdata)
            Array(bibdata.docidentifier).filter_map do |ident|
              isbn_for(ident)
            end
          end

          def isbn_for(identifier)
            return unless identifier.type == "ISBN"

            format = publication_format(identifier.scope)
            value = text_value(identifier.content)
            return unless format && value

            ModelBuilder.isbn(publication_format: format, content: value)
          end

          # Bibdata scopes use PDF/print; IEEE STS uses online/print.
          def publication_format(scope)
            case scope
            when "PDF" then "online"
            when "print" then "print"
            end
          end

          # ---- fixed placeholders matching the IEEE reference ---------

          def apply_content_language(meta)
            meta.content_language(ModelBuilder.content_language)
          end

          def apply_empty_refs(meta)
            meta.std_ref(ModelBuilder.std_ref)
            meta.doc_ref = ModelBuilder.doc_ref
          end

          def apply_release_date(meta)
            meta.release_date(ModelBuilder.release_date)
          end

          def apply_comm_ref(meta)
            meta.comm_ref = ModelBuilder.comm_ref
          end

          def apply_page_count(meta)
            meta.page_count = ModelBuilder.page_count(count: "0")
          end

          def apply_counts(meta, counts)
            meta.counts = counts if counts
          end

          def apply_contrib_groups(meta, participants)
            return unless participants

            participants.contrib_groups.each do |group|
              meta.contrib_group group
            end
          end

          # ---- dates -------------------------------------------------

          def apply_pub_date(meta, bibdata)
            iso = pub_date_value(bibdata)
            return unless iso

            meta.pub_date = ModelBuilder.pub_date(
              date_type: "published",
              iso_8601_date: iso,
              content: long_date(iso),
            )
          end

          def pub_date_value(bibdata)
            iso_date_value(bibdata, "published") ||
              iso_date_value(bibdata, "issued")
          end

          def date_entries(bibdata, type)
            Array(bibdata.date).select { |date| date.type == type }
          end

          def iso_date_value(bibdata, type)
            entry = date_entries(bibdata, type).find do |date|
              date_value(date).match?(/\A\d{4}-\d{2}-\d{2}\z/)
            end
            entry && date_value(entry)
          end

          def date_value(date)
            at = date.at || date.from
            return "" unless at

            at.to_s.strip
          end

          def long_date(iso)
            date = ::Date.strptime(iso, "%Y-%m-%d")
            "#{date.day} #{MONTHS[date.month - 1]} #{date.year}"
          end

          # ---- std-xref (relation updates) ----------------------------

          def apply_cross_references(meta, bibdata)
            update_xrefs(bibdata).each { |xref| meta.std_xref(xref) }
          end

          def update_xrefs(bibdata)
            Array(bibdata.relation).filter_map do |relation|
              standard_cross_reference(relation)
            end
          end

          def standard_cross_reference(relation)
            identifier = relation_identifier(relation)
            return unless identifier && relation.type == "updates"

            label = ieee_label(identifier)
            std_ref = ModelBuilder.standard_ref(
              value: "(Revision of #{label})",
            )
            ModelBuilder.std_xref(type: "revises", std_ref: std_ref)
          end

          def relation_identifier(relation)
            bibitem = relation.bibitem
            return nil unless bibitem

            ids = Array(bibitem.docidentifier)
            entry = ids.find { |ident| ident.scope.nil? } || ids.first
            entry&.content.to_s.strip
          end

          # IEEE 1127-1998 → IEEE Std 1127-1998.
          def ieee_label(identifier)
            return identifier unless identifier.start_with?("IEEE ")
            return identifier if identifier.start_with?("IEEE Std")

            "IEEE Std #{identifier.delete_prefix('IEEE ')}"
          end

          # ---- permissions -------------------------------------------

          def apply_permissions(meta, bibdata)
            copyright = Array(bibdata.copyright).first
            year = copyright_year(copyright) || published_year(bibdata)
            holder = copyright_holder(copyright) || "IEEE"
            owner = copyright_owner_name(copyright) || holder
            meta.permissions(ModelBuilder.permissions(
                               statement: copyright_statement(year, owner),
                               year: year,
                               holder: holder,
                             ))
          end

          def published_year(bibdata)
            iso_date_value(bibdata, "published")&.slice(0, 4)
          end

          def copyright_year(copyright)
            from = copyright&.from
            return nil unless from

            text_value(from)
          end

          def copyright_owner_name(copyright)
            organization = copyright_organization(copyright)
            name_text(organization)
          end

          def copyright_holder(copyright)
            organization = copyright_organization(copyright)
            return nil unless organization

            text_value(organization.abbreviation&.content)
          end

          def copyright_organization(copyright)
            return nil unless copyright

            owner = Array(copyright.owner).first
            owner&.organization
          end

          def copyright_statement(year, owner_name)
            name = canonical_owner_name(owner_name)
            suffix = name.end_with?(".") ? " " : ". "
            "Copyright © #{year} by #{name}#{suffix}All rights reserved."
          end

          def canonical_owner_name(name)
            return IEEE_ORG_NAME if name.nil?
            return IEEE_ORG_NAME if name.include?("Institute of Electrical")

            name
          end

          # ---- abstract ----------------------------------------------

          def apply_abstract(meta, bibdata)
            abstract = Array(bibdata.abstract).first
            return unless abstract

            para = ModelBuilder.paragraph(content: [abstract_text(abstract)])
            meta.abstract(ModelBuilder.abstract(
                            abstract_type: "short", paragraph: [para],
                          ))
          end

          # The Relaton abstract's markup carries its paragraphs as
          # InlineContent blocks; read the plain text off the nodes.
          def abstract_text(abstract)
            nodes = abstract.inline_content.nodes
            paragraphs = nodes.filter_map do |node|
              next unless node.is_a?(::Relaton::Bib::InlineContent::P)

              inline_text(node.inline_content.nodes)
            end
            text = paragraphs.empty? ? inline_text(nodes) : paragraphs.join(" ")
            text_value(text.to_s.gsub(/\s+/, " "))
          end

          def inline_text(node)
            case node
            when ::String then node
            when ::Array then node.map { |n| inline_text(n) }.join
            when ::Relaton::Bib::InlineContent::Br then " "
            when ::Relaton::Bib::InlineContent::Element
              inline_text(node.inline_content.nodes)
            else ""
            end
          end

          # ---- keywords ----------------------------------------------

          def apply_keywords(meta, bibdata)
            keywords = Array(bibdata.keyword).filter_map do |keyword|
              text = keyword_text(keyword)
              next if text.nil? || text.empty?

              ModelBuilder.kwd(content: normalize_keyword(text))
            end
            add_keyword_group(meta, keywords)
          end

          def add_keyword_group(meta, keywords)
            return if keywords.empty?

            meta.kwd_group(ModelBuilder.kwd_group(
                             kwd_group_type: "AuthorFree",
                             kwd: keywords,
                           ))
          end

          def keyword_text(keyword)
            return keyword.to_s.strip if keyword.is_a?(String)

            text = Array(keyword.vocab).map do |vocab|
              vocab.is_a?(String) ? vocab : vocab.content.to_s
            end.join.strip
            text.empty? ? nil : text
          end

          def normalize_keyword(text)
            text.sub("(TM)", "™")
              .sub(/\AIEEE (?=\d)/, "IEEE ")
          end

          # ---- xplore ids --------------------------------------------

          def apply_xplore_ids(meta)
            meta.xplore_article_id = ModelBuilder.xplore_article_id
            meta.xplore_issue = ModelBuilder.xplore_issue
            meta.xplore_pub_id = ModelBuilder.xplore_pub_id
          end

          # ---- product-num -------------------------------------------

          def apply_product_numbers(meta, bibdata)
            Array(bibdata.docidentifier).each do |identifier|
              number = product_number(identifier)
              meta.product_num(number) if number
            end
          end

          def product_number(identifier)
            return unless identifier.type == "IEEE"

            format = product_format(identifier.scope)
            value = text_value(identifier.content)
            return unless format && value

            ModelBuilder.product_num(
              publication_format: format, content: value,
            )
          end

          def product_format(scope)
            case scope
            when "PDF" then "online"
            when "print" then "print"
            end
          end

          # ---- publisher ---------------------------------------------

          def apply_publisher(meta, bibdata)
            contributor = contributor_with_role(bibdata, "publisher")
            organization = contributor&.organization
            return unless organization

            meta.publisher = ModelBuilder.publisher(
              name: publisher_name(organization),
              location: publisher_location,
            )
          end

          def publisher_location
            location = context.profile.identity&.publisher_address
            location.nil? || location.empty? ? IEEE_ADDRESS : location
          end

          def publisher_name(org)
            abbr = org.abbreviation&.content.to_s.strip
            return IEEE_ORG_NAME if abbr == "IEEE"

            text_value(name_text(org)) || abbr
          end

          # ---- contrib groups (society/committee) ---------------------

          def apply_sponsor(meta, bibdata)
            organization = authorizer_organization(bibdata)
            return unless organization

            committee = subdivision_text(organization, "Committee")
            society = society_name(subdivision_text(organization, "Society"))
            return unless committee || society

            meta.std_sponsor = ModelBuilder.std_sponsor(
              committee: committee, society: society,
            )
          end

          def society_name(name)
            return nil unless name
            return name if name.start_with?("IEEE")

            "IEEE #{name}"
          end

          def authorizer_organization(bibdata)
            contributor = contributor_with_role(bibdata, "authorizer")
            contributor&.organization
          end

          def subdivision_text(org, type)
            subdivision = Array(org.subdivision).find do |sub|
              sub.type == type
            end
            return nil unless subdivision

            name_text_from_names(subdivision.name)
          end

          # ---- approval ----------------------------------------------

          def apply_approval(meta, bibdata)
            date_type, iso = approval_date_for(bibdata)
            return unless iso

            meta.approval = build_approval(date_type, iso)
          end

          def build_approval(date_type, iso)
            date = ::Date.strptime(iso, "%Y-%m-%d")
            approval = ModelBuilder.approval_date(
              date_type: date_type,
              iso_8601_date: iso,
              day: date.day,
              month: MONTHS[date.month - 1],
              year: date.year,
            )
            ModelBuilder.approval(date: approval, org_name: IEEE_SA_BOARD)
          end

          # An explicit ieee-sasb-approved date wins; the placeholder
          # (<Date Approved>) falls back to the issued date (the IEEE
          # reference approval-date 2013-12-11 matches the issued date).
          def approval_date_for(bibdata)
            explicit = explicit_approval_date(bibdata)
            return ["approved", explicit] if explicit

            issued = iso_date_value(bibdata, "issued")
            issued ? ["received", issued] : [nil, nil]
          end

          def explicit_approval_date(bibdata)
            entry = date_entries(bibdata, "ieee-sasb-approved").find do |date|
              date_value(date).match?(/\A\d{4}-\d{2}-\d{2}\z/)
            end
            entry && date_value(entry)
          end

          # ---- shared helpers ----------------------------------------

          def text_value(value)
            text = value.to_s.strip
            text.empty? ? nil : text
          end

          def contributor_with_role(bibdata, role_type)
            Array(bibdata.contributor).find do |contributor|
              Array(contributor.role).any? do |role|
                role.type.to_s.include?(role_type)
              end
            end
          end

          def name_text(org)
            return nil unless org

            name_text_from_names(org.name)
          end

          def name_text_from_names(names)
            Array(names).each do |name|
              text = Array(name.content).join.strip
              return text unless text.empty?
            end
            nil
          end
        end
      end
    end
  end
end
