require "metanorma/presentation"

module Metanorma
  module Ieee
    module Presentation
    class Metadata < Metanorma::Presentation::Metadata
      def initialize(lang, script, i18n, fonts_options = {})
        super
        @metadata[:ieee_sasb_approveddate] = "&lt;Date Approved&gt;"
      end

      def images(_isoxml, _out)
        here = File.join(File.dirname(__FILE__), "html")
        suffix = ".emz"
        @icap and suffix = "_icap.emz"
        @icr and suffix = "_icr.emz"
        %i(wp_image001_emz wp_image003_emz wp_image007_emz wp_image008_emz)
          .each do |w|
          img = w.to_s.sub("_emz", suffix)
          set(w, File.expand_path(File.join(here, img)))
        end
      end

      def bibdate(isoxml, _out)
        isoxml.xpath(ns("//bibdata/date[@format = 'ddMMMyyyy']")).each do |d|
          set(:"#{d['type'].tr('-', '_')}date", Metanorma::Presentation::Common::date_range(d))
        end
        draft = isoxml.at(ns("//bibdata/date[@type = 'issued']")) ||
          isoxml.at(ns("//bibdata/date[@type = 'circulated']")) ||
          isoxml.at(ns("//bibdata/date[@type = 'created']")) ||
          isoxml.at(ns("//bibdata/date[@type = 'updated']/on")) ||
          isoxml.at(ns("//bibdata/version/revision-date")) or return
        date = DateTime.parse(draft.text)
        set(:draft_month, date.strftime("%B"))
        set(:draft_year, date.strftime("%Y"))
      rescue StandardError
      end

      # isodoc's #version XPath expressions were regressed during the
      # pubid-2 migration (version -> version/draft, version/revision-date
      # -> date[@type='updated']/on). Restore the correct paths, and support
      # both plain <version>text</version> and structured
      # <version><draft>...</draft></version> forms.
      def version(isoxml, _out)
        set(:edition, isoxml.at(ns("//bibdata/edition#{NOLANG}"))&.text)
        set(:edition_display,
            isoxml.at(ns("//bibdata/edition#{currlang}"))&.text)
        set(:docyear, isoxml.at(ns("//bibdata/copyright/from"))&.text)
        draft = isoxml.at(ns("//bibdata/version/draft"))&.text ||
          isoxml.at(ns("//bibdata/version[not(*)]"))&.text
        set(:draft, draft)
        revdate = isoxml.at(ns("//bibdata/version/revision-date"))&.text ||
          isoxml.at(ns("//bibdata/date[@type='updated']/on"))&.text
        set(:revdate, revdate)
        set(:revdate_monthyear, monthyr(revdate))
        set(:draftinfo,
            draftinfo(get[:draft], get[:revdate]))
      end

      def doctype(isoxml, _out)
        b = isoxml.at(ns("//bibdata/ext/doctype"))&.text or return
        set(:doctype, b.split(/[- ]/).map(&:capitalize).join(" "))
        set(:doctype_abbrev, @labels["doctype_abbrev"][b])
        s = isoxml.at(ns("//bibdata/ext/subdoctype"))&.text and
          set(:docsubtype, s.split(/[- ]/).map(&:capitalize).join(" ")
          .gsub(/^Icap$/, "ICAP"))
        s = isoxml.at(ns("//bibdata/ext/trial-use"))&.text and s == "true" and
          set(:trial_use, true)
      end

      def author(xml, _out)
        super
        society(xml)
        tc(xml)
        wg(xml)
        bg(xml)
        program(xml)
        coverpage_stmt(xml)
      end

      def agency(xml)
        super
        logos = xml.xpath(ns("//bibdata/contributor[xmlns:role/@type = 'author']/" \
                             "organization/logo/image/@src"))
        set(:corporate_author_logos, logos.map { |l| to_datauri(l.value) })
        set(:corporate_author_logo_attrs, contrib_logo_attrs(xml, "author"))
      end

      def coverpage_stmt(xml)
        p = xml.at(ns("//presentation-metadata/coverpage-statement")) and
          set(:coverpage_statement, p.children.to_xml)
      end

      def program(xml)
        p = xml.at(ns("//bibdata/ext/program")) and
          set(:program, p.text)
        @icap and
          set(:program, "IEEE CONFORMITY ASSESSMENT PROGRAM (ICAP)")
      end

      def society(xml)
        society = xml.at(ns("//bibdata/contributor[role/@type = 'authorizer']/" \
                            "organization/subdivision[@type='Society']/name"))&.text ||
          "&lt;Society&gt;"
        set(:society, society)
      end

      def tc(xml)
        tc = xml.at(ns("//bibdata/contributor[role/@type = 'authorizer']/" \
                       "organization/subdivision[@type='Committee']/name"))&.text ||
          "&lt;Committee Name&gt;"
        set(:technical_committee, tc)
      end

      def wg(xml)
        wg = xml.at(ns("//bibdata/contributor[role/@type = 'authorizer']/" \
                       "organization/subdivision[@type='Working group']/name")) or return nil
        set(:working_group, wg.text)
      end

      def bg(xml)
        bg = xml.at(ns("//bibdata/contributor[role/@type = 'authorizer']/" \
                       "organization/subdivision[@type='Balloting group']/name")) or return nil
        set(:balloting_group, bg.text)
        set(:balloting_group_type, bg.parent["subtype"])
      end

      def otherid(isoxml, _out)
        id = "bibdata/docidentifier[@type = 'ISBN']"
        dn = isoxml.at(ns("//#{id}[@scope = 'PDF']"))
        set(:isbn_pdf, dn&.text || "978-0-XXXX-XXXX-X")
        dn = isoxml.at(ns("//#{id}[@scope = 'print']"))
        set(:isbn_print, dn&.text || "978-0-XXXX-XXXX-X")
      end

      def docid(isoxml, _out)
        super
        id = "bibdata/docidentifier[@type = 'IEEE']"
        dn = isoxml.at(ns("//#{id}[@scope = 'PDF']"))
        set(:stdid_pdf, dn&.text || "STDXXXXX")
        dn = isoxml.at(ns("//#{id}[@scope = 'print']"))
        set(:stdid_print, dn&.text || "STDPDXXXXX")
        dn = isoxml.at(ns("//bibdata/docidentifier[@type = 'IEEE-draft']")) and
          set(:docid_draft, dn.text)
        dn = isoxml.at(ns("//bibdata/ext/structuredidentifier/amendment")) and
          set(:amd, dn.text)
        dn = isoxml.at(ns("//bibdata/ext/structuredidentifier/corrigendum")) and
          set(:corr, dn.text)
      end

      def title(isoxml, _out)
        metadata_parse_init(isoxml)
        super
        doctype(isoxml, _out)
        { doctitle: "title-main", full_doctitle: "main",
          abbrev_doctitle: "title-abbrev", provenance_doctitle: "provenance" }
          .each do |k, v|
          t = isoxml.at(ns("//bibdata/title[@type='#{v}']")) and
            set(k, Metanorma::Presentation::Common::to_xml(t.children))
        end
      end

      def metadata_parse_init(isoxml)
        d = isoxml.at(ns("//bibdata/ext/subdoctype"))
        @icap = d&.text&.downcase == "icap"
        @icr = d&.text&.downcase == "industry-connection-report"
        images(isoxml, nil)
      end

      def ddMMMyyyy(isodate)
        Metanorma::I18n::ExtendedDateFormatter.format_iso_date(
          isodate,
          lang: @lang,
          year: "%Y",
          year_month: "%b %Y",
          full: "%d %b %Y",
        )
      end
    end
  end
end
end
