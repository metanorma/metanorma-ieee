# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # IEEE STS v2.0 <front>: <std-meta> built by IeeeMetaTransformer,
        # the legal-notice <notes> (Important Notices and Disclaimers),
        # the participants <sec>, and the front <sec id="front-intro1">
        # carrying the introduction and acknowledgements.
        class FrontTransformer <
          Metanorma::Document::Sts::Transformer::FrontTransformer
          def transform(source, counts: nil)
            clauses = BoilerplateClauses.new(source)
            participants = ParticipantsTransformer.new(
              context, clauses.participants
            )
            ModelBuilder.front(
              std_meta: build_ieee_meta(source, counts, participants),
              notes: build_notes(clauses),
              sec: build_front_sections(source, participants),
            )
          end

          private

          def build_ieee_meta(source, counts, participants)
            IeeeMetaTransformer.new(context).transform(
              source, counts: counts, participants: participants
            )
          end

          def build_notes(clauses)
            sec = LegalNoticeTransformer.new(context).notes_sec(
              clauses.disclaimers, skip: clauses.important_notice
            )
            return [] unless sec

            [ModelBuilder.notes(sec: [sec])]
          end

          def build_front_sections(source, participants)
            sections = []
            participants_sec = participants.section
            sections << participants_sec if participants_sec
            intro = IntroductionTransformer.new(context).transform(source)
            sections << intro if intro
            sections
          end
        end
      end
    end
  end
end
