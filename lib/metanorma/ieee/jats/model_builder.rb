# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      # Factory methods for the Niso::Jats model instances the transformer
      # emits. Models are built through the block form so lutaml-model
      # records setter-call order, which is the serialisation order for
      # ordered and mixed-content mappings.
      module ModelBuilder
        module_function

        # ---- document containers -------------------------------------

        def standards_document(**attrs)
          Niso::Jats::StandardsDocument.new do |doc|
            fill_document_identity(doc, attrs)
            fill_document_parts(doc, attrs)
          end
        end

        def fill_document_identity(doc, attrs)
          fill_document_status(doc, attrs)
          fill_document_lang(doc, attrs)
        end

        def fill_document_status(doc, attrs)
          doc.article_status = attrs[:article_status]
          doc.content_type = attrs[:content_type]
          doc.dtd_version = "1.7"
          doc.revision = attrs[:revision]
          doc.std_status = attrs[:std_status]
        end

        def fill_document_lang(doc, attrs)
          unless blank?(attrs[:open_access])
            doc.open_access = attrs[:open_access]
          end
          doc.lang = attrs[:lang] unless blank?(attrs[:lang])
        end

        def fill_document_parts(doc, attrs)
          doc.front = attrs[:front] if attrs[:front]
          doc.body = attrs[:body] if attrs[:body]
          doc.back = attrs[:back] if attrs[:back]
        end

        def front(std_meta: nil, notes: [], sec: [], ack: [])
          Niso::Jats::StandardsFront.new do |f|
            f.std_meta = std_meta if std_meta
            Array(notes).each { |n| f.notes n }
            Array(sec).each { |s| f.sec s }
            Array(ack).each { |a| f.ack a }
          end
        end

        def body(sec: [], paragraphs: [])
          Niso::Jats::Body.new do |b|
            Array(paragraphs).each { |p| b.p p }
            Array(sec).each { |s| b.sec s }
          end
        end

        def back(ack: [], app_group: nil)
          Niso::Jats::Back.new do |b|
            Array(ack).each { |a| b.ack a }
            b.app_group app_group if app_group
          end
        end

        # ---- std-meta ------------------------------------------------

        def std_meta
          Niso::Jats::StdMeta.new { |m| yield m if block_given? }
        end

        def std_id(content:, std_id_type: "doi")
          Niso::Jats::StdId.new do |e|
            e.std_id_type = std_id_type
            e.content = content.to_s
          end
        end

        def std_designation(content_type:, content:)
          Niso::Jats::StdDesignation.new do |e|
            e.content_type = content_type
            e.content = content.to_s
          end
        end

        def xplore_article_id(content = "")
          Niso::Jats::XploreArticleId.new do |e|
            e.content = content.to_s
          end
        end

        def xplore_issue(content = "")
          Niso::Jats::XploreIssue.new do |e|
            e.content = content.to_s
          end
        end

        def xplore_pub_id(content = "")
          Niso::Jats::XplorePubId.new do |e|
            e.content = content.to_s
          end
        end

        def product_num(publication_format:, content:)
          Niso::Jats::ProductNum.new do |e|
            e.publication_format = publication_format
            e.content = content.to_s
          end
        end

        def ics(code:, desc: nil)
          Niso::Jats::Ics.new do |e|
            e.ics_code(Niso::Jats::IcsCode.new(content: code.to_s))
            e.ics_desc(Niso::Jats::IcsDesc.new(content: desc.to_s)) if desc
          end
        end

        def std_title_group(intro_title: nil, main_title: nil,
                            full_title: nil, alt_titles: [])
          Niso::Jats::StdTitleGroup.new do |g|
            g.std_intro_title std_intro_title(intro_title) if intro_title
            g.std_main_title std_main_title(main_title)
            g.std_full_title std_full_title(full_title || main_title)
            Array(alt_titles).each { |a| g.alt_title a }
          end
        end

        def std_intro_title(content)
          Niso::Jats::StdIntroTitle.new(content: [content])
        end

        def std_main_title(content)
          Niso::Jats::StdMainTitle.new(content: content)
        end

        def std_full_title(content)
          Niso::Jats::StdFullTitle.new(content: content)
        end

        def alt_title(&block)
          Niso::Jats::AltTitle.new do |a|
            yield(a) if block
          end
        end

        def related_article(related_article_type:, content: [])
          Niso::Jats::RelatedArticle.new do |ra|
            ra.related_article_type = related_article_type
            Array(content).each do |piece|
              if piece.is_a?(String)
                ra.content piece
              else
                ra.std piece
              end
            end
          end
        end

        def std_identifier(identifier)
          Niso::Jats::Std.new { |s| s.content identifier.to_s }
        end

        def related_edition(edition_text:)
          related_article(
            related_article_type: "edition",
            content: [Niso::Jats::Edition.new(content: edition_text)],
          )
        end

        # ---- contrib groups -------------------------------------------

        def contrib_group(content_type: nil, contrib: [])
          Niso::Jats::ContribGroup.new do |g|
            g.content_type = content_type if content_type
            Array(contrib).each { |c| g.contrib c }
          end
        end

        def contrib(contrib_type: "", id: nil, name: nil, collab: nil,
                    role: nil)
          Niso::Jats::Contrib.new do |c|
            c.contrib_type = contrib_type.to_s
            c.id = id if id
            c.name_alternatives name_alternatives(*name) if name&.any?
            c.collab_alternatives collab_alternatives(collab) if collab
            c.role role_model(role) if role
          end
        end

        def name_alternatives(given_names, surname)
          Niso::Jats::NameAlternatives.new do |na|
            na.string_name string_name(given_names, surname)
          end
        end

        def string_name(given_names, surname)
          Niso::Jats::StringName.new do |sn|
            sn.specific_use = "display"
            if given_names
              sn.given_names(Niso::Jats::GivenNames.new(content: given_names))
            end
            sn.surname(Niso::Jats::Surname.new(content: surname)) if surname
          end
        end

        def collab_alternatives(name)
          Niso::Jats::CollabAlternatives.new do |ca|
            ca.collab(Niso::Jats::Collab.new { |c| c.content = name })
          end
        end

        def role_model(text)
          Niso::Jats::Role.new { |r| r.content text }
        end

        def committee(content)
          Niso::Jats::Committee.new { |c| c.content = content }
        end

        def society(content)
          Niso::Jats::Society.new { |c| c.content = content }
        end

        def std_sponsor(committee: nil, society: nil)
          Niso::Jats::StdSponsor.new do |sp|
            sp.committee self.committee(committee) if committee
            sp.content " of the " if committee && society
            sp.society self.society(society) if society
          end
        end

        def partner(secretariat:)
          Niso::Jats::Partner.new do |p|
            p.secretariat(Niso::Jats::Secretariat.new(content: secretariat))
          end
        end

        def isbn(publication_format:, value:)
          Niso::Jats::Isbn.new do |i|
            i.publication_format = publication_format
            i.specific_use = "ISBN-13"
            i.content = value.to_s
          end
        end

        def publisher(name: nil, loc: nil)
          Niso::Jats::Publisher.new do |p|
            p.publisher_name publisher_name(name) if name
            p.publisher_loc publisher_loc(loc) if loc
          end
        end

        def publisher_name(name)
          Niso::Jats::PublisherName.new { |n| n.content name }
        end

        def publisher_loc(loc)
          Niso::Jats::PublisherLoc.new { |l| l.content loc }
        end

        # ---- dates / approval / permissions -------------------------

        def date_parts(iso_date)
          match = /\A(\d{4})-(\d{2})-(\d{2})\z/.match(iso_date.to_s)
          return [nil, nil, nil] unless match

          year, month, day = match.captures
          [day.to_i.to_s, MONTHS[month.to_i - 1], year]
        end

        MONTHS = %w[January February March April May June July August September
                    October November December].freeze

        def pub_date(iso_8601_date:, date_type: "published")
          day, month, year = date_parts(iso_8601_date)
          Niso::Jats::PubDate.new do |d|
            d.date_type = date_type
            d.iso_8601_date = iso_8601_date
            d.day Niso::Jats::Day.new(content: day) if day
            d.month Niso::Jats::Month.new(content: month) if month
            d.year Niso::Jats::Year.new(content: year) if year
          end
        end

        def approval(iso_8601_date:, stds_body: "IEEE-SA Standards Board")
          Niso::Jats::Approval.new do |a|
            a.approval_date approval_date(iso_8601_date)
            a.stds_body Niso::Jats::StdsBody.new(content: stds_body)
          end
        end

        def approval_date(iso_8601_date)
          day, month, year = date_parts(iso_8601_date)
          Niso::Jats::ApprovalDate.new do |d|
            d.date_type = "approved"
            d.iso_8601_date = iso_8601_date
            d.day Niso::Jats::Day.new(content: day) if day
            d.month Niso::Jats::Month.new(content: month) if month
            d.year Niso::Jats::Year.new(content: year) if year
          end
        end

        def reaffirm_date(iso_8601_date:)
          day, month, year = date_parts(iso_8601_date)
          Niso::Jats::ReaffirmDate.new do |d|
            d.iso_8601_date = iso_8601_date
            d.day Niso::Jats::Day.new(content: day) if day
            d.month Niso::Jats::Month.new(content: month) if month
            d.year Niso::Jats::Year.new(content: year) if year
          end
        end

        def supplementary_material(paragraphs: [])
          Niso::Jats::SupplementaryMaterial.new do |sm|
            Array(paragraphs).each { |p| sm.p p }
          end
        end

        def permissions
          Niso::Jats::Permissions.new { |p| yield p if block_given? }
        end

        def copyright_statement(content)
          Niso::Jats::CopyrightStatement.new { |c| c.content content }
        end

        def copyright_year(content)
          Niso::Jats::CopyrightYear.new { |c| c.content = content }
        end

        def copyright_holder(content)
          Niso::Jats::CopyrightHolder.new { |c| c.content content }
        end

        def license(paragraphs: [])
          Niso::Jats::License.new do |l|
            Array(paragraphs).each do |text|
              l.license_p(Niso::Jats::LicenseParagraph.new do |lp|
                lp.content text
              end)
            end
          end
        end

        def abstract(abstract_type: "short", paragraphs: [])
          Niso::Jats::Abstract.new do |a|
            a.abstract_type = abstract_type if abstract_type
            Array(paragraphs).each { |p| a.p p }
          end
        end

        def kwd_group(kwd_group_type:, kwds: [])
          Niso::Jats::KwdGroup.new do |g|
            g.kwd_group_type = kwd_group_type if kwd_group_type
            Array(kwds).each do |k|
              g.kwd(Niso::Jats::Kwd.new { |kw| kw.content k.to_s })
            end
          end
        end

        def counts(fig_count: 0, table_count: 0, equation_count: 0,
                   ref_count: 0)
          Niso::Jats::Counts.new do |c|
            c.fig_count Niso::Jats::FigCount.new(count: fig_count.to_s)
            c.table_count Niso::Jats::TableCount.new(count: table_count.to_s)
            c.equation_count Niso::Jats::EquationCount.new(
              count: equation_count.to_s,
            )
            c.ref_count Niso::Jats::RefCount.new(count: ref_count.to_s)
          end
        end

        def notes(sec: [])
          Niso::Jats::Notes.new do |n|
            Array(sec).each { |s| n.sec s }
          end
        end

        def ack(id: nil, content_type: nil, title: nil, content: [])
          Niso::Jats::Ack.new do |a|
            a.content_type = content_type if content_type
            a.id = id if id
            a.title Niso::Jats::Title.new(content: [title]) if title
            Array(content).each { |item| append_sec_item(a, item) }
          end
        end

        def app_group(app: [])
          Niso::Jats::AppGroup.new do |g|
            Array(app).each { |a| g.app a }
          end
        end

        def app(id: nil, label: nil, title: nil, content: [])
          Niso::Jats::App.new do |a|
            a.id = id if id
            a.label Niso::Jats::Label.new(content: [label]) if label
            a.title Niso::Jats::Title.new(content: [title]) if title
            Array(content).each { |item| append_sec_item(a, item) }
          end
        end

        # ---- body blocks ---------------------------------------------

        def section(id: nil, label: nil, title: nil, content: [])
          Niso::Jats::Sec.new do |sec|
            sec.id = id if id
            sec.label Niso::Jats::Label.new(content: [label]) if label
            sec.title Niso::Jats::Title.new(content: [title]) if title
            Array(content).each { |item| append_sec_item(sec, item) }
          end
        end

        SEC_ITEM_ATTRIBUTES = {
          Niso::Jats::Paragraph => :p,
          Niso::Jats::Sec => :sec,
          Niso::Jats::List => :list,
          Niso::Jats::DefList => :def_list,
          Niso::Jats::TableWrap => :table_wrap,
          Niso::Jats::Fig => :fig,
          Niso::Jats::DispFormula => :disp_formula,
          Niso::Jats::BoxedText => :boxed_text,
          Niso::Jats::DispQuote => :disp_quote,
          Niso::Jats::Preformat => :preformat,
          Niso::Jats::RefList => :ref_list,
          Niso::Jats::Code => :code,
        }.freeze

        def append_sec_item(target, item)
          return if item.nil?

          attr = SEC_ITEM_ATTRIBUTES[item.class]
          return unless attr && target.class.attributes.key?(attr)

          target.public_send(attr, item)
        end

        def paragraph(id: nil)
          Niso::Jats::Paragraph.new do |p|
            p.id = id if id
            yield p if block_given?
          end
        end

        def inline_text(target, text)
          return if text.nil? || text.to_s.empty?

          if target.class.attributes.key?(:content)
            target.content text.to_s
          end
        end

        def inline_append(target, kind, value)
          if target.class.attributes.key?(kind)
            target.public_send(kind, value)
          elsif target.class.attributes.key?(:content)
            target.content(value.to_s)
          end
        end

        def bold(content)
          Niso::Jats::Bold.new(content: Array(content))
        end

        def italic(content)
          Niso::Jats::Italic.new(content: Array(content))
        end

        def monospace(content)
          Niso::Jats::Monospace.new(content: content.to_s)
        end

        def sub(content)
          Niso::Jats::Sub.new(content: Array(content))
        end

        def sup(content)
          Niso::Jats::Sup.new(content: Array(content))
        end

        def xref(rid: nil, text: nil, ref_type: "other")
          Niso::Jats::Xref.new do |x|
            x.ref_type = ref_type
            x.rid = rid if rid
            x.content text.to_s unless text.to_s.empty?
          end
        end

        def ext_link(href: nil, content: nil)
          Niso::Jats::ExtLink.new do |l|
            l.ext_link_type = "uri"
            l.href = href if href
            l.content content.to_s unless content.to_s.empty?
          end
        end

        def fn(id: nil, label: nil, paragraphs: [])
          Niso::Jats::Fn.new do |f|
            f.id = id if id
            f.label Niso::Jats::Label.new(content: [label]) if label
            Array(paragraphs).each { |p| f.p p }
          end
        end

        def list(list_type: "bullet", items: [])
          Niso::Jats::List.new do |l|
            l.list_type = list_type if list_type
            Array(items).each { |i| l.list_item i }
          end
        end

        def list_item(paragraphs: [], lists: [])
          Niso::Jats::ListItem.new do |li|
            Array(paragraphs).each { |p| li.p p }
            Array(lists).each { |l| li.list l }
          end
        end

        def def_list(items: [])
          Niso::Jats::DefList.new do |dl|
            Array(items).each { |i| dl.def_item i }
          end
        end

        def def_item(term: nil, paragraphs: [])
          Niso::Jats::DefItem.new do |di|
            di.term(Niso::Jats::Term.new { |t| t.content = term }) if term
            if paragraphs&.any?
              di.def(Niso::Jats::Def.new do |d|
                Array(paragraphs).each { |p| d.p p }
              end)
            end
          end
        end

        def table_wrap(id: nil, label: nil, caption: nil, table: nil)
          Niso::Jats::TableWrap.new do |tw|
            tw.id = id if id
            tw.label Niso::Jats::Label.new(content: [label]) if label
            if caption
              tw.caption(Niso::Jats::Caption.new do |c|
                c.title Niso::Jats::Title.new(content: [caption])
              end)
            end
            tw.table table if table
          end
        end

        def table(thead: nil, tbodies: [])
          Niso::Jats::Table.new do |t|
            t.thead thead if thead
            Array(tbodies).each { |b| t.tbody b }
          end
        end

        def thead(rows: [])
          Niso::Jats::Thead.new do |h|
            Array(rows).each { |r| h.tr r }
          end
        end

        def tbody(rows: [])
          Niso::Jats::Tbody.new do |b|
            Array(rows).each { |r| b.tr r }
          end
        end

        def tr(cells: [], header: [])
          Niso::Jats::Tr.new do |r|
            Array(header).each { |c| r.th c }
            Array(cells).each { |c| r.td c }
          end
        end

        def th(&)
          Niso::Jats::Th.new(&)
        end

        def td(&)
          Niso::Jats::Td.new(&)
        end

        def fig(id: nil, label: nil, caption: nil, graphic: nil)
          Niso::Jats::Fig.new do |f|
            f.id = id if id
            f.label Niso::Jats::Label.new(content: [label]) if label
            if caption
              f.caption(Niso::Jats::Caption.new do |c|
                c.title Niso::Jats::Title.new(content: [caption])
              end)
            end
            f.graphic graphic if graphic
          end
        end

        def graphic(href: nil)
          Niso::Jats::Graphic.new { |g| g.href = href if href }
        end

        def disp_formula(id: nil, content: [])
          Niso::Jats::DispFormula.new do |f|
            f.id = id if id
            Array(content).each { |c| f.content c }
          end
        end

        def boxed_text(content: [], position: nil)
          Niso::Jats::BoxedText.new do |b|
            b.position = position if position
            Array(content).each { |c| b.p c }
          end
        end

        def disp_quote(paragraphs: [])
          Niso::Jats::DispQuote.new do |q|
            Array(paragraphs).each { |p| q.p p }
          end
        end

        def preformat(content: [])
          Niso::Jats::Preformat.new do |p|
            Array(content).each { |c| p.content c.to_s }
          end
        end

        def ref_list(id: nil, title: nil, refs: [])
          Niso::Jats::RefList.new do |rl|
            rl.id = id if id
            rl.title Niso::Jats::Title.new(content: [title]) if title
            Array(refs).each { |r| rl.ref r }
          end
        end

        def ref(id: nil, label: nil, mixed_citation: nil)
          Niso::Jats::Ref.new do |r|
            r.id = id if id
            r.label Niso::Jats::Label.new(content: [label]) if label
            if mixed_citation
              r.mixed_citation(Niso::Jats::MixedCitation.new do |mc|
                mc.content mixed_citation
              end)
            end
          end
        end

        def blank?(value)
          value.nil? || value.to_s.empty?
        end
      end
    end
  end
end
