# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      module Renderers
        # "NOTE—" runs into the text of a note to a term.
        class Term < Metanorma::Iso::Docx::Renderers::TermRenderer
          private

          def append_label(para, text, **)
            return unless text

            para << (text.end_with?("—") ? text : "#{text} ")
          end
        end
      end
    end
  end
end
