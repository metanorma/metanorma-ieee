# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # The IEEE participants boilerplate yields two views of the same
        # lists: the front <sec sec-type="participants1"> (officer and
        # member lists whose items reference the contributors) and the
        # <std-meta><contrib-group> entries (one group per boilerplate
        # subclause). Contributors are numbered contrib1.. across groups
        # in document order so the list xrefs and contrib ids agree.
        class ParticipantsTransformer < Base
          CONTENT_TYPES = {
            "-wg" => "Working Group",
            "-bg" => "individual balloting committee",
            "-sb" => "IEEE-SA Standards Board",
          }.freeze

          PARTICIPANT_TYPES = %w[officeholder officemember
                                 officeorgmember].freeze

          def initialize(context, clause)
            super(context)
            @clause = clause
          end

          def contrib_groups
            @contrib_groups ||= groups.map do |group|
              build_contrib_group(group)
            end
          end

          def section
            return nil unless @clause && groups.any?

            children = groups.map { |group| build_group_sec(group) }
            ModelBuilder.sec(
              sec_type: "participants1",
              title: section_title,
            ) do |sec|
              children.each { |child| sec.sec child }
            end
          end

          private

          def groups
            @groups ||= assign_contrib_ids(raw_groups)
          end

          def raw_groups
            Array(@clause&.subsection).filter_map do |subclause|
              entries, intro = parse_entries(subclause)
              next if entries.empty? && intro.nil?

              group_record(subclause, entries, intro)
            end
          end

          def assign_contrib_ids(group_list)
            index = 0
            group_list.each do |group|
              group[:entries].each do |entry|
                index += 1
                entry[:id] = "contrib#{index}"
              end
            end
            group_list
          end

          def group_record(subclause, entries, intro)
            {
              content_type: content_type(subclause),
              intro: intro,
              entries: entries,
            }
          end

          def parse_entries(subclause)
            entries = []
            intro = nil
            Array(subclause.paragraphs).each do |paragraph|
              entry = participant_entry(paragraph)
              entries << entry if entry
              intro = intro_paragraph(paragraph, intro)
            end
            [entries, intro]
          end

          def participant_entry(paragraph)
            case paragraph_type(paragraph)
            when "officeholder"
              officer_entry(paragraph)
            when "officemember", "officeorgmember"
              member_entry(paragraph)
            end
          end

          def intro_paragraph(paragraph, current)
            return current if current || PARTICIPANT_TYPES
              .include?(paragraph_type(paragraph))

            paragraph
          end

          def paragraph_type(paragraph)
            paragraph.type_attr.to_s
          end

          def officer_entry(paragraph)
            name = inline_text(paragraph.strong)
            role = inline_text(paragraph.em)
            if name.empty? || role.empty?
              name, role = officer_text_parts(paragraph, name, role)
            end
            return nil if name.empty?

            person_entry(name, role)
          end

          def officer_text_parts(paragraph, name, role)
            parsed_name, _separator, parsed_role = rendered(paragraph)
              .partition(", ")
            [name.empty? ? parsed_name.strip : name,
             role.empty? ? parsed_role.strip : role]
          end

          def member_entry(paragraph)
            name = rendered(paragraph)
            return nil if name.empty?

            if paragraph_type(paragraph) == "officeorgmember"
              { name: name, role: nil, org: true, emeritus: false }
            else
              person_entry(name, nil)
            end
          end

          def person_entry(name, role)
            text = name.to_s.strip
            emeritus = text.end_with?("*")
            text = text.delete_suffix("*").strip
            {
              name: text,
              role: normalize_role(role),
              org: false,
              emeritus: emeritus,
            }
          end

          def normalize_role(role)
            text = role.to_s.strip
            text.empty? ? nil : text
          end

          def inline_text(nodes)
            Array(nodes).map { |node| rendered(node) }.join(" ").strip
          end

          def rendered(node)
            Metanorma::Document::Sts::Transformer::RenderedTextExtractor
              .text_of(node).to_s.strip
          end

          def content_type(subclause)
            id = subclause.id.to_s
            CONTENT_TYPES.each do |suffix, name|
              return name if id.end_with?(suffix)
            end
            ""
          end

          def section_title
            title = @clause.title ? rendered(@clause.title) : ""
            title.empty? ? "Participants" : title
          end

          def build_contrib_group(group)
            contribs = group[:entries].map { |entry| build_contrib(entry) }
            ModelBuilder.contrib_group(
              content_type: group[:content_type],
              contrib: contribs,
            )
          end

          def build_contrib(entry)
            contrib = ModelBuilder.contrib(**contrib_attributes(entry))
            contrib.emeritus = "yes" if entry[:emeritus]
            contrib
          end

          def contrib_attributes(entry)
            {
              id: entry[:id],
              contrib_type: contrib_type(entry),
              name_alternatives: contrib_name_alternatives(entry),
              collab: contrib_collab(entry),
              role: contrib_role(entry),
            }
          end

          def contrib_name_alternatives(entry)
            entry[:org] ? nil : build_name_alternatives(entry)
          end

          def contrib_collab(entry)
            entry[:org] ? ModelBuilder.collab(content: entry[:name]) : nil
          end

          def contrib_role(entry)
            entry[:role] ? ModelBuilder.role(text: entry[:role]) : nil
          end

          def build_name_alternatives(entry)
            given, _separator, surname = entry[:name].rpartition(" ")
            surname = entry[:name] if surname.empty?
            ModelBuilder.name_alternatives(
              given_names: given.empty? ? nil : given.strip,
              surname: surname.empty? ? nil : surname.strip,
            )
          end

          def contrib_type(entry)
            return "member" unless entry[:role]

            entry[:role].downcase.gsub(/\s+/, "-")
          end

          def build_group_sec(group)
            officers, members = group[:entries].partition do |entry|
              !entry[:role].to_s.empty?
            end
            ModelBuilder.sec(sec_type: "participants-sec") do |sec|
              sec.title = ModelBuilder.title(content: [])
              append_group_content(sec, group[:intro], officers, members)
            end
          end

          def append_group_content(sec, intro, officers, members)
            append_intro(sec, intro)
            append_list(sec, officers, "officers") if officers.any?
            append_list(sec, members, nil) if members.any?
          end

          def append_intro(sec, paragraph)
            return unless paragraph

            niso = paragraph_transformer.transform(paragraph)
            para = ModelBuilder.from_niso(::Sts::IeeeSts::Paragraph, niso)
            sec.paragraph para if para
          end

          def append_list(sec, entries, list_content)
            items = entries.map { |entry| participant_item(entry) }
            sec.list ModelBuilder.list(
              list_type: "simple",
              list_content: list_content,
              list_item: items,
            )
          end

          def participant_item(entry)
            xref = ModelBuilder.xref(
              ref_type: "contrib",
              rid: entry[:id],
              content: participant_label(entry),
            )
            ModelBuilder.list_item(
              paragraph: [ModelBuilder.paragraph(xref: xref)],
            )
          end

          def participant_label(entry)
            return entry[:name] unless entry[:role]

            "#{entry[:name]}, #{entry[:role]}"
          end
        end
      end
    end
  end
end
