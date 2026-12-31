# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      module Renderers
        # "NOTE—" runs into the text of a single note. Notes numbered in a
        # series take IEEE's list l17, which prints "NOTE 1—".
        class Note < Metanorma::Iso::Docx::Renderers::NoteRenderer
          LIST = 17

          def initialize(lists:, **)
            super(**)
            @lists = lists
          end

          def render(note, doc)
            number = note.autonum.to_s[/\A\d+\z/]&.to_i
            return super unless number

            @number = series(number)
            @context.with_note do
              with_inline_label(note, doc, :multiple_note)
            end
          ensure
            @number = nil
          end

          private

          # The numbering instance of the series the note continues.
          def series(number)
            @series = @lists.add(LIST, start: number) unless
              @series && number == @last.to_i + 1
            @last = number
            @series
          end

          def append_label(para, text, **)
            return para.numbering(@number, 0) if @number

            para << text if text
          end
        end
      end
    end
  end
end
