# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Orchestrator producing a Sts::IeeeSts::Standard root. The front
        # matter is built natively from bibdata; the body/back content is
        # walked by the shared engine transformer tree and re-parsed into
        # the Sts::IeeeSts element vocabulary.
        class DocumentTransformer <
          Metanorma::Document::Sts::Transformer::DocumentTransformer
          def transform(source)
            pre_register_reference_ids(source)
            body = build_body(source)
            back = build_back(source)
            counts = DocumentCounts.new(body: body, back: back).counts
            root_model(source, body, back, counts)
          end

          def root_model(source, body, back, counts)
            ModelBuilder.standard(
              dtd_version: dtd_version,
              revision: revision_for(source),
              front: build_front(source, counts),
              body: body,
              back: back,
            )
          end

          def dtd_version
            context.profile.dtd_version
          end

          private

          def build_front(source, counts = nil)
            return nil unless source.has_metadata?

            context.build(FrontTransformer).new(context)
              .transform(source, counts: counts)
          end

          def build_body(source)
            niso = context.build(BodyTransformer).new(context).transform(source)
            ieee_model(::Sts::IeeeSts::Body, niso)
          end

          def build_back(source)
            return nil unless source.has_back?

            niso = context.build(BackTransformer).new(context).transform(source)
            ieee_model(::Sts::IeeeSts::Back, niso)
          end

          # The engine emits the shared NISO STS content tree; the IEEE
          # content model is an ISOSTS-family subset with the same element
          # vocabulary, so the serialized content re-parses cleanly into
          # the typed Sts::IeeeSts model.
          def ieee_model(klass, niso_model)
            return nil unless niso_model

            klass.from_xml(niso_model.to_xml)
          end

          # The IEEE reference pins revision="yes" on approved documents.
          def revision_for(source)
            bibdata = source.bibdata
            return nil unless bibdata

            status = bibdata.status
            return nil unless status

            stage_text(status) == "draft" ? "no" : "yes"
          end

          def stage_text(status)
            stages = Array(status.stage)
            stage = stages.find { |item| /\A[[:alpha:]]/.match?(item.content.to_s) } ||
              stages.first
            stage ? stage.content.to_s.strip : ""
          end

          def inject_namespaces(xml)
            Metanorma::Document::Sts.inject_namespaces(xml)
          end

          def inject_processing_meta(xml)
            Metanorma::Document::Sts.inject_processing_meta(
              xml, context.profile
            )
          end

          def fix_lang_attribute(xml)
            Metanorma::Document::Sts.fix_lang_attribute(xml)
          end
        end
      end
    end
  end
end
