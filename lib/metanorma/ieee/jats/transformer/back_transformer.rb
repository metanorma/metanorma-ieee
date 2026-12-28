# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds the JATS `<back>`: the acknowledgements `ack` (from the
        # preface) and the annexes as `<app-group><app>`.
        class BackTransformer < Base
          def transform(source)
            ack = acknowledgements(source)
            apps = annexes(source)
            app_group = apps.empty? ? nil : ModelBuilder.app_group(app: apps)
            return nil if ack.empty? && app_group.nil?

            ModelBuilder.back(ack: ack, app_group: app_group)
          end

          private

          def acknowledgements(source)
            acknowledgement = source.preface&.acknowledgements
            return [] unless acknowledgement

            [ModelBuilder.ack(
              id: section_transformer.section_id(acknowledgement),
              content_type: "back-ack1",
              title: section_transformer.title_for(acknowledgement) ||
                "Acknowledgements",
              content: section_transformer.content_of(acknowledgement),
            )]
          end

          def annexes(source)
            source.annexes.map { |annex| transform_annex(annex) }
          end

          def transform_annex(annex)
            ModelBuilder.app(
              id: section_transformer.section_id(annex),
              label: section_transformer.annex_label(annex),
              title: section_transformer.title_for(annex),
              content: section_transformer.content_of(annex),
            )
          end
        end
      end
    end
  end
end
