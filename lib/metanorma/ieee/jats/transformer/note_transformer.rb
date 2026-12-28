# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds JATS note-like models for NoteBlock, ExampleBlock,
        # AdmonitionBlock, QuoteBlock and SourcecodeBlock nodes.
        class NoteTransformer < Base
          def transform(note_block)
            paragraphs = Array(note_block.content).map do |para|
              paragraph_transformer.transform(para)
            end
            paragraphs = [text_paragraph(note_block)] if paragraphs.empty?
            ModelBuilder.boxed_text(content: paragraphs)
          end

          def transform_admonition(block)
            paragraphs = Array(block.paragraphs).map do |para|
              paragraph_transformer.transform(para)
            end
            paragraphs = [text_paragraph(block)] if paragraphs.empty?
            ModelBuilder.boxed_text(content: paragraphs, position: "anchor")
          end

          def transform_example(block)
            paragraphs = Array(block.paragraphs).map do |para|
              paragraph_transformer.transform(para)
            end
            paragraphs = [text_paragraph(block)] if paragraphs.empty?
            ModelBuilder.boxed_text(content: paragraphs)
          end

          def transform_quote(block)
            paragraphs = Array(block.paragraphs).map do |para|
              paragraph_transformer.transform(para)
            end
            ModelBuilder.disp_quote(paragraphs: paragraphs)
          end

          def transform_sourcecode(block)
            text = RenderedTextExtractor.text_of(block.body || block)
            ModelBuilder.preformat(content: [text])
          end

          private

          def text_paragraph(block)
            text = RenderedTextExtractor.text_of(block)
            ModelBuilder.paragraph do |para|
              para.content text unless text.empty?
            end
          end
        end
      end
    end
  end
end
