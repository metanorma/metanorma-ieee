# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Orchestrates the presentation XML → IEEE JATS v1.7 conversion.
        class DocumentTransformer < Base
          def transform(source)
            ModelBuilder.standards_document(
              article_status: article_status(source),
              content_type: content_type(source),
              revision: revision(source),
              std_status: std_status(source),
              front: front_transformer.transform(source),
              body: body_transformer.transform(source),
              back: back_transformer.transform(source),
            )
          end

          def transform_to_xml(source)
            transform(source).to_xml(declaration: true, encoding: "UTF-8",
                                     indent: 0)
          end

          def front_transformer
            @front_transformer ||= context.build(FrontTransformer)
          end

          def body_transformer
            @body_transformer ||= context.build(BodyTransformer)
          end

          def back_transformer
            @back_transformer ||= context.build(BackTransformer)
          end

          private

          def article_status(source)
            stage = source.status_stage.downcase
            %w[active draft developing].include?(stage) ? "active" : "inactive"
          end

          def content_type(source)
            ext = source.ext
            subdoctype = ext&.subdoctype.to_s.strip
            doctype = doctype_of(source)
            return subdoctype if %w[amendment corrigendum].include?(subdoctype)
            return "errata" if subdoctype == "erratum"
            return doctype if %w[standard guide
                                 recommended-practice].include?(doctype)
            return "standard" if doctype == "international-standard"

            doctype
          end

          def doctype_of(source)
            Metanorma::Iso::Document::Doctype.code(source.bibdata).to_s.strip
          end

          def revision(source)
            source.relations.any? { |r| r.type == "updates" } ? "yes" : "no"
          end

          def std_status(source)
            case source.status_stage.downcase
            when "draft" then "unapproved-draft"
            when "superseded" then "inactive-superseded"
            when "withdrawn" then "inactive-withdrawn"
            else "active"
            end
          end
        end
      end
    end
  end
end
