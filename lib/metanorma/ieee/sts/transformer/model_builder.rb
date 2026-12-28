# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Factory methods for building Sts::IeeeSts model instances.
        # Zero Nokogiri — all models are constructed via lutaml-model.
        module ModelBuilder
          module_function

          def standard(dtd_version: "IEEE-2.0", revision: nil,
                       front: nil, body: nil, back: nil)
            ::Sts::IeeeSts::Standard.new do |std|
              std.dtd_version = dtd_version
              std.revision = revision if revision
              std.front = front if front
              std.body = body if body
              std.back = back if back
            end
          end

          def front(std_meta: nil, notes: [], sec: [])
            ::Sts::IeeeSts::Front.new do |f|
              f.std_meta = std_meta if std_meta
              Array(notes).each { |n| f.notes n }
              Array(sec).each { |s| f.sec s }
            end
          end

          def notes(id: nil, label: nil, title: nil, paragraph: [],
                    sec: [])
            ::Sts::IeeeSts::Notes.new do |n|
              n.id = id if id
              append_notes_label(n, label)
              append_notes_title(n, title)
              Array(paragraph).each { |p| n.paragraph p }
              Array(sec).each { |s| n.sec s }
            end
          end

          def append_notes_label(notes, label)
            return unless label

            notes.label = ::Sts::IsoSts::Label.new(content: [label])
          end

          def append_notes_title(notes, title)
            return unless title

            notes.title = ::Sts::IsoSts::Title.new(content: [title])
          end

          def counts(fig_count: 0, table_count: 0, equation_count: 0,
                     ref_count: 0)
            ::Sts::IeeeSts::Counts.new do |c|
              c.fig_count = count_model(::Sts::IeeeSts::FigCount, fig_count)
              c.table_count =
                count_model(::Sts::IeeeSts::TableCount, table_count)
              c.equation_count =
                count_model(::Sts::IeeeSts::EquationCount, equation_count)
              c.ref_count = count_model(::Sts::IeeeSts::RefCount, ref_count)
            end
          end

          def count_model(klass, value)
            klass.new(count: value.to_s)
          end

          def contrib_group(id: nil, content_type: nil, contrib: [])
            ::Sts::IeeeSts::ContribGroup.new do |group|
              group.id = id if id
              group.content_type = content_type if content_type
              Array(contrib).each { |c| group.contrib c }
            end
          end

          def contrib(id: nil, contrib_type: nil, name_alternatives: nil,
                      role: nil, collab: nil)
            ::Sts::IeeeSts::Contrib.new do |c|
              c.id = id if id
              c.contrib_type = contrib_type if contrib_type
              c.name_alternatives name_alternatives if name_alternatives
              c.collab collab if collab
              c.role role if role
            end
          end

          def name_alternatives(given_names: nil, surname: nil)
            sn = ::Sts::IsoSts::StringName.new
            append_given_names(sn, given_names)
            append_surname(sn, surname)
            na = ::Sts::IsoSts::NameAlternatives.new
            na.string_name sn
            na
          end

          def append_given_names(name, given_names)
            return unless given_names

            name.given_names =
              ::Sts::IsoSts::GivenNames.new(content: [given_names])
          end

          def append_surname(name, surname)
            return unless surname

            name.surname = ::Sts::IsoSts::Surname.new(content: [surname])
          end

          def role(text:)
            ::Sts::IsoSts::Role.new do |r|
              r.italic ::Sts::IsoSts::Italic.new(content: [text])
            end
          end

          def collab(content:)
            ::Sts::IsoSts::Collab.new(content: Array(content))
          end

          def xref(ref_type: nil, rid: nil, content: nil)
            ::Sts::IsoSts::Xref.new do |x|
              x.ref_type = ref_type if ref_type
              x.rid = rid if rid
              x.content = content if content
            end
          end

          def boxed_text(paragraph: [], list: [], def_list: [], id: nil)
            ::Sts::IeeeSts::BoxedText.new do |bt|
              bt.id = id if id
              Array(paragraph).each { |p| bt.paragraph p }
              Array(list).each { |l| bt.list l }
              Array(def_list).each { |d| bt.def_list d }
            end
          end

          # Re-parse a NISO STS model (the engine's shared content
          # vocabulary) into the IEEE STS element class.
          def from_niso(klass, niso_model)
            return nil unless niso_model

            klass.from_xml(niso_model.to_xml)
          end

          def std_meta
            ::Sts::IeeeSts::StdMeta.new do |meta|
              yield meta if block_given?
            end
          end

          def title_wrap(main: nil, full: nil, lang: nil)
            ::Sts::IsoSts::TitleWrap.new do |tw|
              tw.xml_lang = lang if lang
              if main
                tw.main = ::Sts::IsoSts::TitleMain.new(content: [main])
              end
              unless full.nil?
                tw.full = ::Sts::IsoSts::TitleFull.new(content: Array(full))
              end
            end
          end

          def std_ident(std_ids: [], isbns: [])
            ::Sts::IeeeSts::StdIdent.new do |si|
              if Array(std_ids).any?
                si.std_id_group = ::Sts::IeeeSts::StdIdGroup.new(
                  std_id: Array(std_ids),
                )
              end
              Array(isbns).each { |i| si.isbn i }
            end
          end

          def std_id(std_id_type:, content: nil)
            ::Sts::IeeeSts::StdId.new(std_id_type: std_id_type,
                                      content: content)
          end

          def isbn(publication_format:, content:, specific_use: "ISBN-13")
            ::Sts::IeeeSts::Isbn.new(
              publication_format: publication_format,
              specific_use: specific_use,
              content: Array(content),
            )
          end

          def content_language(content: [])
            ::Sts::IsoSts::ContentLanguage.new(content: Array(content))
          end

          def std_ref(content: [], type: nil, id: nil)
            ::Sts::IsoSts::StdRef.new do |sr|
              sr.id = id if id
              sr.type = type if type
              Array(content).each { |c| sr.content c }
            end
          end

          def doc_ref(content: [])
            ::Sts::IsoSts::DocRef.new(content: Array(content))
          end

          def pub_date(date_type: "published", iso_8601_date: nil, content: nil)
            ::Sts::IeeeSts::PubDate.new(
              date_type: date_type,
              iso_8601_date: iso_8601_date,
              content: content,
            )
          end

          def release_date(content: [])
            ::Sts::IsoSts::ReleaseDate.new(content: Array(content))
          end

          def comm_ref(content: [])
            ::Sts::IsoSts::CommRef.new(content: Array(content))
          end

          def page_count(count: nil)
            ::Sts::IsoSts::PageCount.new(count: count)
          end

          def std_xref(type: nil, std_ref: nil)
            ::Sts::IsoSts::StandardCrossReference.new do |sx|
              sx.type = type if type
              sx.std_ref = std_ref if std_ref
            end
          end

          def standard_ref(value: nil, type: nil)
            ::Sts::IsoSts::StandardRef.new(
              value: value, type: type,
            )
          end

          def permissions(statement: nil, year: nil, holder: nil)
            ::Sts::IsoSts::Permissions.new do |perms|
              append_copyright_statement(perms, statement)
              append_copyright_year(perms, year)
              append_copyright_holder(perms, holder)
            end
          end

          def append_copyright_statement(perms, statement)
            return unless statement

            perms.copyright_statement(
              ::Sts::IsoSts::CopyrightStatement.new(content: [statement]),
            )
          end

          def append_copyright_year(perms, year)
            return unless year

            perms.copyright_year(
              ::Sts::IsoSts::CopyrightYear.new(content: year.to_s),
            )
          end

          def append_copyright_holder(perms, holder)
            return unless holder

            perms.copyright_holder(
              ::Sts::IsoSts::CopyrightHolder.new(content: [holder]),
            )
          end

          def abstract(abstract_type: nil, paragraph: [], id: nil)
            ::Sts::IeeeSts::Abstract.new do |a|
              a.id = id if id
              a.abstract_type = abstract_type if abstract_type
              Array(paragraph).each { |p| a.paragraph p }
            end
          end

          def kwd_group(kwd_group_type: nil, kwd: [], id: nil)
            ::Sts::IeeeSts::KwdGroup.new do |g|
              g.id = id if id
              g.kwd_group_type = kwd_group_type if kwd_group_type
              Array(kwd).each { |k| g.kwd k }
            end
          end

          def kwd(content:, content_type: nil, id: nil)
            ::Sts::IeeeSts::Kwd.new(
              id: id, content_type: content_type, content: content,
            )
          end

          def xplore_article_id(content: nil)
            ::Sts::IeeeSts::XploreArticleId.new(content: content)
          end

          def xplore_issue(content: nil)
            ::Sts::IeeeSts::XploreIssue.new(content: content)
          end

          def xplore_pub_id(content: nil)
            ::Sts::IeeeSts::XplorePubId.new(content: content)
          end

          def product_num(publication_format:, content:)
            ::Sts::IeeeSts::ProductNum.new(
              publication_format: publication_format, content: content,
            )
          end

          def publisher(name: nil, location: nil)
            ::Sts::IsoSts::Publisher.new do |pub|
              append_publisher_name(pub, name)
              append_publisher_loc(pub, location)
            end
          end

          def append_publisher_name(pub, name)
            return unless name

            pub.publisher_name(
              ::Sts::IsoSts::PublisherName.new(content: [name]),
            )
          end

          def append_publisher_loc(pub, location)
            return unless location

            pub.publisher_loc(
              ::Sts::IsoSts::PublisherLoc.new(content: [location]),
            )
          end

          def std_sponsor(committee: nil, society: nil)
            ::Sts::IeeeSts::StdSponsor.new do |sponsor|
              sponsor.content("Sponsor ")
              append_committee(sponsor, committee)
              sponsor.content(" of the ") if committee && society
              append_society(sponsor, society)
            end
          end

          def append_committee(sponsor, committee)
            return unless committee

            sponsor.committee(
              ::Sts::IeeeSts::Committee.new(content: committee),
            )
          end

          def append_society(sponsor, society)
            return unless society

            sponsor.society(
              ::Sts::IeeeSts::Society.new(content: society),
            )
          end

          def approval(date:, org_name: nil)
            ::Sts::IeeeSts::Approval.new do |appr|
              appr.approval_date date
              append_org_name(appr, org_name)
            end
          end

          def append_org_name(approval, org_name)
            return unless org_name

            approval.std_org_name = ::Sts::IeeeSts::StdOrgName.new(
              content: org_name,
            )
          end

          def approval_date(date_type: nil, iso_8601_date: nil, day: nil,
                            month: nil, year: nil)
            ::Sts::IeeeSts::ApprovalDate.new do |date|
              date.date_type = date_type if date_type
              date.iso_8601_date = iso_8601_date if iso_8601_date
              date.day = ::Sts::IsoSts::Day.new(content: [day.to_s]) if day
              date.month = ::Sts::IsoSts::Month.new(content: [month]) if month
              date.year = ::Sts::IsoSts::Year.new(content: year.to_s) if year
            end
          end

          def paragraph(content: [], id: nil, xref: nil)
            ::Sts::IeeeSts::Paragraph.new do |p|
              p.id = id if id
              Array(content).each { |c| p.content c }
              p.xref xref if xref
            end
          end

          def body(sec: [], paragraph: [])
            ::Sts::IeeeSts::Body.new do |b|
              Array(paragraph).each { |p| b.paragraph p }
              Array(sec).each { |s| b.sec s }
            end
          end

          def back(app_group: [], ref_list: [])
            ::Sts::IeeeSts::Back.new do |b|
              Array(app_group).each { |a| b.app_group a }
              Array(ref_list).each { |r| b.ref_list r }
            end
          end

          def app_group(app: [])
            ::Sts::IeeeSts::AppGroup.new do |g|
              Array(app).each { |a| g.app a }
            end
          end

          def sec(id: nil, label: nil, title: nil, sec_type: nil, &block)
            ::Sts::IeeeSts::Sec.new do |s|
              s.id = id if id
              s.sec_type = sec_type if sec_type
              s.label = ::Sts::IsoSts::Label.new(content: [label]) if label
              s.title = ::Sts::IsoSts::Title.new(content: [title]) if title
              block&.call(s)
            end
          end

          def title(content: [])
            ::Sts::IsoSts::Title.new(content: Array(content))
          end

          def label(content: [])
            ::Sts::IsoSts::Label.new(content: Array(content))
          end

          def list(list_type: "bullet", list_item: [], id: nil,
                   list_content: nil)
            ::Sts::IeeeSts::List.new do |l|
              l.id = id if id
              l.list_type = list_type if list_type
              l.list_content = list_content if list_content
              Array(list_item).each { |i| l.list_item i }
            end
          end

          def list_item(paragraph: [], label: nil)
            ::Sts::IeeeSts::ListItem.new do |li|
              li.label = ::Sts::IsoSts::Label.new(content: [label]) if label
              Array(paragraph).each { |p| li.paragraph p }
            end
          end

          def def_list(def_item: [], id: nil)
            ::Sts::IeeeSts::DefList.new do |dl|
              dl.id = id if id
              Array(def_item).each { |i| dl.def_item i }
            end
          end

          def def_item(term: nil, definition: nil, id: nil)
            ::Sts::IeeeSts::DefItem.new do |di|
              di.id = id if id
              di.term = term if term
              di.definition = definition if definition
            end
          end

          def term(content: [])
            ::Sts::IeeeSts::Term.new(content: Array(content))
          end

          def def(paragraph: [])
            ::Sts::IsoSts::Def.new(paragraph: Array(paragraph))
          end

          def app(id: nil, content_type: nil, label: nil, title: nil, &block)
            ::Sts::IeeeSts::App.new do |a|
              a.id = id if id
              a.content_type = content_type if content_type
              a.label = ::Sts::IsoSts::Label.new(content: [label]) if label
              a.title = ::Sts::IsoSts::Title.new(content: [title]) if title
              block&.call(a)
            end
          end

          def ref_list(title: nil, ref: [], content_type: nil, id: nil)
            ::Sts::IeeeSts::RefList.new do |rl|
              rl.id = id if id
              rl.content_type = content_type if content_type
              if title
                rl.title = ::Sts::IsoSts::Title.new(content: [title])
              end
              Array(ref).each { |r| rl.ref r }
            end
          end

          def ref(id: nil, label: nil, mixed_citation: [])
            ::Sts::IeeeSts::Ref.new do |r|
              r.id = id if id
              r.label = ::Sts::IsoSts::Label.new(content: [label]) if label
              Array(mixed_citation).each { |mc| r.mixed_citation mc }
            end
          end

          def mixed_citation(content: [], publication_type: nil,
                             publication_format: nil)
            ::Sts::IeeeSts::MixedCitation.new do |mc|
              mc.publication_type = publication_type if publication_type
              mc.publication_format = publication_format if publication_format
              Array(content).each { |c| mc.content c }
            end
          end

          def disp_formula(id: nil, label: nil, content: [])
            ::Sts::IeeeSts::DispFormula.new do |df|
              df.id = id if id
              df.label = ::Sts::IsoSts::Label.new(content: [label]) if label
              Array(content).each { |c| df.content c }
            end
          end
        end
      end
    end
  end
end
