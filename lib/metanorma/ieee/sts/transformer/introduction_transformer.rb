# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # The front Introduction section (front-intro1) of the IEEE
        # reference: the preface introduction's admonition as a
        # <boxed-text>, its paragraphs, and the acknowledgements as a
        # nested <sec>.
        class IntroductionTransformer < Base
          FRONT_INTRO_ID = "front-intro1"

          def transform(source)
            intro = source.introduction
            acknowledgement = source.typed_root.preface&.acknowledgements
            return nil unless intro || acknowledgement

            ModelBuilder.from_niso(
              ::Sts::IeeeSts::Sec, intro_section(intro, acknowledgement)
            )
          end

          private

          def intro_section(intro, acknowledgement)
            ::Sts::NisoSts::Section.new do |sec|
              sec.id = FRONT_INTRO_ID
              append_title(sec, intro)
              append_content(sec, intro)
              child = acknowledgement_sec(acknowledgement)
              sec.sec child if child
            end
          end

          def append_title(sec, intro)
            title = intro&.title ? text_of(intro.title) : ""
            title = "Introduction" if title.empty?
            sec.title = ::Sts::NisoSts::Title.new(content: [title])
          end

          def append_content(sec, intro)
            return unless intro

            attrs = Metanorma::Document::Sts::Transformer::BlockDispatcher::
              TYPED_ATTR_DISPATCH.keys
            Metanorma::Document::Sts::Transformer::SourceOrder.entries(
              intro, attrs
            ).each do |attr, item|
              next unless item.is_a?(Lutaml::Model::Serializable)

              append_block(sec, attr, item)
            end
          end

          def append_block(sec, attr, item)
            if attr == :admonitions
              boxed = build_boxed_text(item)
              sec.boxed_text boxed if boxed
            else
              results = []
              dispatcher.dispatch_block(attr, item, results)
              section_transformer.append_section_content(sec, results)
            end
          end

          def build_boxed_text(admonition)
            ::Sts::NisoSts::BoxedText.new do |boxed|
              boxed.paragraphs paragraph_transformer.transform(admonition)
            end
          end

          def acknowledgement_sec(acknowledgement)
            return nil unless acknowledgement

            ::Sts::NisoSts::Section.new do |sec|
              title = acknowledgement.title
              title = title ? text_of(title) : ""
              unless title.empty?
                sec.title = ::Sts::NisoSts::Title.new(content: [title])
              end
              content = section_transformer.content_of(acknowledgement)
              section_transformer.append_section_content(sec, content)
            end
          end

          def text_of(node)
            Metanorma::Document::Sts::Transformer::RenderedTextExtractor
              .text_of(node).to_s.strip
          end
        end
      end
    end
  end
end
