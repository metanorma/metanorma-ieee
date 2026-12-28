# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Builds the IEEE STS legal-notice structures from the boilerplate
        # clauses: the front <notes> section (the "Important Notices and
        # Disclaimers" clause minus its IMPORTANT NOTICE subclause) and the
        # body <sec sec-type="warning"> (the IMPORTANT NOTICE clause).
        class LegalNoticeTransformer < Base
          # Front <notes> sec for the disclaimers clause; the IMPORTANT
          # NOTICE subclause is excluded (it becomes the body warning).
          def notes_sec(disclaimers_clause, skip: nil)
            return nil unless disclaimers_clause

            niso = build_sec(disclaimers_clause, skip: skip)
            ModelBuilder.from_niso(::Sts::IeeeSts::Sec, niso)
          end

          # Body <sec sec-type="warning"> for the IMPORTANT NOTICE clause.
          def warning_section(notice_clause)
            return nil unless notice_clause

            build_sec(notice_clause, sec_type: "warning")
          end

          private

          def build_sec(clause, skip: nil, sec_type: nil)
            ::Sts::NisoSts::Section.new do |sec|
              sec.type = sec_type if sec_type
              append_title(sec, clause)
              append_children(sec, clause, skip)
            end
          end

          def append_children(sec, clause, skip)
            content = section_transformer.content_of(clause)
            section_transformer.append_section_content(sec, content)
            Array(clause.subsection).each do |sub|
              next if skip && sub.equal?(skip)

              child = build_sec(sub)
              sec.sec child if child
            end
          end

          def append_title(sec, clause)
            title = clause.title ? title_text(clause) : ""
            return if title.empty?

            sec.title = ::Sts::NisoSts::Title.new(content: [title])
          end

          def title_text(clause)
            Metanorma::Document::Sts::Transformer::RenderedTextExtractor
              .text_of(clause.title).to_s.strip
          end
        end
      end
    end
  end
end
