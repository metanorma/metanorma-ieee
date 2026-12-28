# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # IEEE body content: the IMPORTANT NOTICE clause as the leading
        # <sec sec-type="warning">, then the source sections in document
        # order. The preface (introduction, acknowledgements) lives in
        # <front>; the boilerplate statements do not become body
        # sections.
        class BodyTransformer <
          Metanorma::Document::Sts::Transformer::BodyTransformer
          def include_preface_in_body?
            false
          end

          def transform(source)
            sections = []
            warning = warning_section(source)
            sections << warning if warning
            source.sections.each do |clause|
              sec = dispatcher.dispatch(clause)
              sections << sec if sec
            end
            Metanorma::Document::Sts::Transformer::ModelBuilder.body(
              sec: sections,
            )
          end

          private

          def warning_section(source)
            notice = BoilerplateClauses.new(source).important_notice
            LegalNoticeTransformer.new(context).warning_section(notice)
          end
        end
      end
    end
  end
end
