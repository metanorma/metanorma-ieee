# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      module Renderers
        # Table and figure captions. In the body Word numbers them by list,
        # so the typed "Table 1" is left out; annex captions, and those of
        # amendments, which number the standard they amend, keep it.
        module Caption
          private

          def caption(name, para, numbered: true)
            label = numbered && listed? && number_label(name)
            return unlisted(name, para) unless label

            each_ordered_element(name) do |type, child|
              next if child.equal?(label)

              if type == :text then @inline_renderer.add_text(para, child)
              else @inline_renderer.dispatch_inline(child, para)
              end
            end
          end

          def listed?
            !@context.in_annex && !source_numbered?
          end

          # An amendment keeps the numbers its source writes, where the ISO
          # converter has the hook for that.
          def source_numbered?
            @context.in_amendment &&
              @context.respond_to?(:amendment_source_numbers) &&
              @context.amendment_source_numbers
          end

          def number_label(name)
            return unless name.class.attributes.key?(:span)

            Array(name.span)
              .find { |span| span.class_attr == "fmt-caption-label" }
          end

          def unlisted(name, para)
            para.numbering(0, 0)
            @inline_renderer.render(name, para)
          end
        end
      end
    end
  end
end
