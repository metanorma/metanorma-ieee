# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds the JATS `<front>`: `<std-meta>`, the boilerplate
        # `<notes>`, the participants section and the introduction.
        class FrontTransformer < Base
          def transform(source)
            ModelBuilder.front(
              std_meta: std_meta_transformer.transform(source),
              notes: notes(source),
              sec: front_sections(source),
            )
          end

          def std_meta_transformer
            @std_meta_transformer ||= context.build(StdMetaTransformer)
          end

          private

          def notes(source)
            clauses = legal_clauses(source).reject { |c| participants?(c) }
            return [] if clauses.empty?

            sections = clauses.map do |clause|
              section_transformer.transform(clause)
            end
            [ModelBuilder.notes(sec: sections)]
          end

          def front_sections(source)
            sections = []
            participants = legal_clauses(source).find { |c| participants?(c) }
            sections << participants_section(participants) if participants
            introduction = source.preface&.introduction
            sections << introduction_section(introduction) if introduction
            sections
          end

          def participants_section(clause)
            ModelBuilder.section(
              id: section_transformer.section_id(clause),
              title: section_transformer.title_for(clause) || "Participants",
            )
          end

          def introduction_section(section)
            ModelBuilder.section(
              id: section_transformer.section_id(section),
              title: section_transformer.title_for(section) || "Introduction",
              content: section_transformer.content_of(section),
            )
          end

          def legal_clauses(source)
            Array(source.boilerplate&.legal_statement).flat_map do |statement|
              Array(statement.subsection)
            end
          end

          def participants?(clause)
            return true if clause.id == "boilerplate-participants"
            return true if clause.type == "participants"

            section_transformer.title_for(clause).to_s.strip == "Participants"
          end
        end
      end
    end
  end
end
