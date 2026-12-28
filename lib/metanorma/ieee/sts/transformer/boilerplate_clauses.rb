# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Locates the IEEE boilerplate clauses (legal notices and
        # participants) in the typed document model. The boilerplate is
        # the carrier of the front <notes>, the front participants
        # <sec>, and the body <sec sec-type="warning"> (the IMPORTANT
        # NOTICE clause).
        class BoilerplateClauses
          def initialize(source)
            @source = source
          end

          # The legal-statement clause carrying the disclaimers
          # ("Important Notices and Disclaimers Concerning IEEE
          # Standards Documents").
          def disclaimers
            clauses.find do |clause|
              clause_id(clause).include?("disclaimers")
            end || clauses.first
          end

          # The legal-statement clause carrying the participants lists.
          def participants
            clauses.find { |clause| clause_id(clause).include?("participants") }
          end

          # The IMPORTANT NOTICE clause nested inside the disclaimers
          # clause; the IEEE reference carries it as the body warning
          # section, not as a front note.
          def important_notice
            Array(disclaimers&.subsection).find do |clause|
              title_of(clause).match?(/\Aimportant notice\z/i)
            end
          end

          private

          def legal_statement
            Array(@source.typed_root.boilerplate&.legal_statement).first
          end

          def clauses
            Array(legal_statement&.subsection)
          end

          def clause_id(clause)
            clause.id.to_s
          end

          def title_of(clause)
            clause.title ? text_of(clause.title).strip : ""
          end

          def text_of(title)
            Metanorma::Document::Sts::Transformer::RenderedTextExtractor
              .text_of(title).to_s
          end
        end
      end
    end
  end
end
