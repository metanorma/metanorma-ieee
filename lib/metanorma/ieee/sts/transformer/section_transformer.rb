# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # IEEE STS clause sections carry no @sec-type: the reference
        # marks only the front warning section and the participant
        # sections (built explicitly by the front transformer).
        class SectionTransformer <
          Metanorma::Document::Sts::Transformer::SectionTransformer
          def content_of(source_clause)
            content = []
            entries_for(source_clause).each do |attr, item|
              append_content(content, attr, item)
            end
            content
          end

          def section_type(_clause)
            nil
          end

          private

          def entries_for(source_clause)
            attrs = Metanorma::Document::Sts::Transformer::BlockDispatcher::
              TYPED_ATTR_DISPATCH.keys +
              Metanorma::Document::Sts::Transformer::SectionTransformer::
              NESTED_ATTRS
            Metanorma::Document::Sts::Transformer::SourceOrder.entries(
              source_clause, attrs
            )
          end

          def append_content(content, attr, item)
            return unless item.is_a?(Lutaml::Model::Serializable)

            append_dispatch(content, attr, item)
          end

          def append_dispatch(content, attr, item)
            return append_model(content, transform(item)) if attr == :clause
            return append_terms(content, item) if attr == :terms
            return append_term(content, item) if attr == :term

            dispatcher.dispatch_block(attr, item, content)
          end

          def append_term(content, item)
            append_model(content, terms_transformer.transform_term(item))
          end

          def append_terms(content, item)
            return if item.is_a?(Metanorma::Standoc::Document::Terms::Term)

            append_model(content, terms_transformer.transform(item))
          end

          def append_model(content, item)
            content << item if item
          end

          def terms_transformer
            @terms_transformer ||= TermsTransformer.new(context)
          end
        end
      end
    end
  end
end
