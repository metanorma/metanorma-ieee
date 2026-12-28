# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # IEEE STS v2.0 <front>: <std-meta> built by IeeeMetaTransformer.
        # The IEEE reference carries notices/participants/introduction as
        # front sections; preface content is carried through the body by
        # the engine default (include_preface_in_body?).
        class FrontTransformer <
          Metanorma::Document::Sts::Transformer::FrontTransformer
          def transform(source)
            ModelBuilder.front(std_meta: build_ieee_meta(source),
                               sec: front_sections(source))
          end

          def front_sections(_source)
            []
          end

          private

          def build_ieee_meta(source)
            IeeeMetaTransformer.new(context).transform(source.bibdata)
          end
        end
      end
    end
  end
end
