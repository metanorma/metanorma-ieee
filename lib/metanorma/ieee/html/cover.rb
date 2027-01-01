# frozen_string_literal: true

module Metanorma
  module Ieee
    module Html
      # The cover lines of the IEEE title page, read from bibdata: the
      # amendment, the developing committee and society, the SA Standards
      # Board approval and the descriptors.
      module Cover
        # What the shared stage and date bands read of bibdata
        StageFacts = Struct.new(:status, :ext)
        DateFacts = Struct.new(:date)

        APPROVAL_DATE = "ieee-sasb-approved"
        # the format of the dates as IEEE writes them ("06 May 2026")
        DATE_FORMAT = "ddMMMyyyy"

        def render_coverpage(doc)
          bibdata = doc.bibdata
          return "" unless bibdata

          render_liquid("cover.html.liquid", cover_assigns(bibdata))
        end

        def cover_assigns(bibdata)
          {
            "doc_id" => extract_primary_doc_id,
            "title" => extract_display_title(bibdata),
            "amendment" => cover_amendment(bibdata),
            "stage_html" => cover_stage_html(bibdata),
            "dates_html" => cover_dates_html(bibdata),
            "descriptors" => Array(bibdata.keyword).join(", "),
            **cover_development_assigns(bibdata),
          }
        end

        # A white paper is not developed for nor approved by the Standards
        # Board: its cover names the committee alone.
        def cover_development_assigns(bibdata)
          if cover_doctype_value(bibdata).to_s.casecmp?("whitepaper")
            return { "tc_html" => cover_tc_html(bibdata) }
          end

          society = cover_authorizer_name(bibdata, "Society")
          society = "IEEE #{society}" if society && !society.start_with?("IEEE ")
          {
            "standard" => true,
            "committee" => cover_authorizer_name(bibdata, "Committee"),
            "society" => society,
            "approved" => cover_approval_date(bibdata),
          }
        end

        # The type in the document language. metanorma reads <doctype> of this
        # model only after 3.6.30.
        def cover_doctype_value(bibdata)
          types = Array(safe_attr(safe_attr(bibdata, :ext), :doctype_element))
          type = types.find { |t| safe_attr(t, :language) == language } ||
            types.first
          cover_date_text(type) || super
        end

        # The maturity band names the stage alone: every date is shown once,
        # in the date list or on the approval line.
        def cover_stage_html(bibdata)
          super(StageFacts.new(bibdata.status, bibdata.ext))
        end

        def cover_dates_html(bibdata)
          dates = cover_dates(bibdata).reject { |d| d.type == APPROVAL_DATE }
          super(DateFacts.new(dates))
        end

        private

        # One entry per date: the presentation XML repeats each date in the
        # IEEE format, and holds a "<Date Approved>" text where none is set.
        def cover_dates(bibdata)
          dates = Array(bibdata.date).reject { |d| d.format == "text" }
          dates.group_by(&:type).flat_map do |_type, entries|
            formatted = entries.select { |d| d.format == DATE_FORMAT }
            (formatted.empty? ? entries : formatted)
              .uniq { |d| cover_date_text(d.on || d.from) }
          end
        end

        def cover_approval_date(bibdata)
          date = cover_dates(bibdata).find { |d| d.type == APPROVAL_DATE }
          date && cover_date_text(date.on)
        end

        def cover_authorizer_name(bibdata, type)
          subdivisions = Array(bibdata.contributor).select do |c|
            Array(c.role).any? { |r| r.type == "authorizer" }
          end.flat_map { |c| Array(c.organization&.subdivision) }
          subdivision = subdivisions.find { |s| s.type == type }
          subdivision && cover_subdivision_name(subdivision)
        end

        # metanorma has this after 3.6.30. It is repeated here so that the
        # cover also renders with the older releases the gemspec allows.
        def cover_subdivision_name(subdivision)
          Array(safe_attr(subdivision, :name)).each do |name|
            text = cover_date_text(name) ||
              Array(safe_attr(name, :content)).join
            return text.strip unless text.strip.empty?
          end
          nil
        end

        def cover_amendment(bibdata)
          id = bibdata.ext&.structuredidentifier
          return nil unless id

          [id.amendment && "Amendment #{id.amendment}",
           id.corrigendum && "Corrigenda #{id.corrigendum}"].compact.join(" ")
        end
      end
    end
  end
end
