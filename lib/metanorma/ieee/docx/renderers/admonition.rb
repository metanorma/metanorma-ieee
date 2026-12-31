# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      module Renderers
        # IEEE admonitions have no box of their own; an editorial note takes
        # the zzHelp style throughout.
        class Admonition < Metanorma::Iso::Docx::Renderers::AdmonitionRenderer
          def render(admonition, doc)
            @editorial = admonition.type == "editorial"
            render_title(admonition, doc)
            render_body(admonition, doc)
          ensure
            @editorial = false
          end

          def build_paragraph(key)
            super(@editorial ? :editorial : key)
          end
        end
      end
    end
  end
end
