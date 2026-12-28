# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds the front-matter `<contrib-group>` elements from the
        # IEEE "Participants" boilerplate clauses.
        #
        # Each untyped paragraph in a participants clause anchors one
        # group: its contributors are the paragraphs that follow it.
        # Officeholder paragraphs carry their role in a `span.au_role`
        # and/or an organisation in `span.organization`; member
        # paragraphs whose name ends with "*" are emeritus.
        class ContribGroupTransformer < Base
          SKIP_TYPES = %w[officeorgrepmemberhdr emeritus_sign].freeze
          MEMBER_TYPES = %w[officemember officeorgmember
                            officeorgrepmember].freeze
          SKIP_NAME_SPANS = %w[organization au_role].freeze
          LIAISON_RE = /(IEEE[- ]?SA Standards Board [Ll]iaisons)/
          GROUP_WORDS = ["Working Group", "subcommittee",
                         "balloting group", "Standards Board"].join("|")
          GROUP_RE = /the ((.+?)(?:#{GROUP_WORDS}) )/

          def transform(source)
            @contrib_counter = 0
            clause = participants_clause(source)
            return [] unless clause

            Array(clause.subsection).flat_map { |sub| clause_groups(sub) }
          end

          private

          def participants_clause(source)
            Array(source.boilerplate&.legal_statement).each do |statement|
              Array(statement.subsection).each do |clause|
                return clause if participants?(clause)
              end
            end
            nil
          end

          def participants?(clause)
            return true if clause.id == "boilerplate-participants"
            return true if clause.type == "participants"

            section_transformer.title_for(clause).to_s.strip == "Participants"
          end

          def clause_groups(clause)
            paragraphs = Array(clause.paragraphs)
            groups = []
            paragraphs.each_with_index do |para, index|
              next unless para.type_attr.nil?

              groups << build_group(clause, para, paragraphs[(index + 1)..])
            end
            groups
          end

          def build_group(clause, anchor, followers)
            contribs = Array(followers).filter_map { |para| contrib_for(para) }
            ModelBuilder.contrib_group(
              content_type: content_type_for(clause, anchor),
              contrib: contribs,
            )
          end

          def contrib_for(para)
            type = para.type_attr.to_s
            return nil if SKIP_TYPES.include?(type)
            return pseudo_contrib(para) if type.empty?

            @contrib_counter += 1
            typed_contrib(para, type, @contrib_counter)
          end

          def pseudo_contrib(para)
            name = collected_text(para, skip_classes: SKIP_NAME_SPANS)
            given, surname = split_name(name)
            ModelBuilder.contrib(contrib_type: "", id: "contrib0",
                                 name: [given, surname])
          end

          def typed_contrib(para, type, number)
            role = span_text(para, "au_role")
            organization = span_text(para, "organization")
            name = split_emeritus_name(name_text(para))
            contrib_type = contrib_type_for(type, role, name[2])
            contrib_model(contrib_type, number, name[0, 2], organization,
                          role_for(contrib_type, role, name[2]))
          end

          def contrib_model(contrib_type, number, name, organization, role)
            ModelBuilder.contrib(
              contrib_type: contrib_type, id: "contrib#{number}",
              name: name, collab: organization.empty? ? nil : organization,
              role: role
            )
          end

          def contrib_type_for(type, role, emeritus)
            base = if role.empty?
                     MEMBER_TYPES.include?(type) ? "member" : ""
                   else
                     role.downcase.gsub(/\s+/, "-").split(",").first
                   end
            emeritus ? "#{base}-emeritus" : base
          end

          def role_for(contrib_type, role, emeritus)
            return "Member Emeritus" if emeritus
            return nil if contrib_type == "member" || role.empty?

            role
          end

          def name_text(para)
            strong = Array(para.strong).first
            node = strong || para
            collected_text(node, skip_classes: SKIP_NAME_SPANS)
          end

          def split_emeritus_name(name)
            emeritus = name.end_with?("*")
            given, surname = split_name(name.sub(/\*\s*\z/, "").strip)
            [given, surname, emeritus]
          end

          def split_name(name)
            text = name.to_s.strip
            return [nil, nil] if text.empty?

            match = /\A(.*\S)\s+(\S+)\z/.match(text)
            match ? [match[1], match[2]] : [nil, text]
          end

          def content_type_for(clause, para)
            id = clause.id.to_s
            return "Working Group" if id.include?("-participants-wg")
            return "Balloting Group" if id.include?("-participants-bg")
            return "Standards Board" if id.include?("-participants-sb")

            fallback_content_type(collected_text(para, skip_classes: []))
          end

          def fallback_content_type(text)
            if text.match?(/liaisons/i)
              match = LIAISON_RE.match(text)
              return match[1] if match
            end
            match = GROUP_RE.match(text)
            match ? match[1].strip : ""
          end

          def span_text(para, css_class)
            span = find_span(para, css_class)
            span ? collected_text(span, skip_classes: []) : ""
          end

          def find_span(node, css_class)
            return nil unless node.is_a?(Lutaml::Model::Serializable)
            return node if span_element?(node) && node.class_attr == css_class

            find_child_span(node, css_class)
          end

          def find_child_span(node, css_class)
            node.each_mixed_content do |child|
              found = find_span(child, css_class)
              return found if found
            end
            nil
          end

          def span_element?(node)
            node.is_a?(Metanorma::Document::Components::Inline::SpanElement)
          end

          def collected_text(node, skip_classes:)
            parts = []
            walk_text(node, parts, skip_classes)
            parts.join.gsub(/\s+/, " ").strip
          end

          def walk_text(node, parts, skip_classes)
            return if node.nil?
            return parts << node if node.is_a?(String)
            return unless node.is_a?(Lutaml::Model::Serializable)
            return if skipped_span?(node, skip_classes)

            walk_node_text(node, parts, skip_classes)
          end

          def skipped_span?(node, skip_classes)
            span_element?(node) && skip_classes.include?(node.class_attr)
          end

          def walk_node_text(node, parts, skip_classes)
            before = parts.length
            node.each_mixed_content do |child|
              walk_text(child, parts, skip_classes)
            end
            return unless parts.length == before

            text = RenderedTextExtractor.text_of(node)
            parts << text unless text.empty?
          end
        end
      end
    end
  end
end
