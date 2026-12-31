# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      module Renderers
        # A page break, which may also turn the page: +turn+ is called with
        # the orientation the break asks for.
        class PageBreak
          def initialize(&turn)
            @turn = turn
          end

          def render(node, doc)
            @turn.call(node.orientation, doc)
          end
        end
      end
    end
  end
end
