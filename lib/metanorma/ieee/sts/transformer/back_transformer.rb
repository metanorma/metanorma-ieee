# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # IEEE back matter: annexes become <app> elements inside
        # <app-group> (with annex-type, content-type inform-annex /
        # norm-annex, and any embedded references rendered as a
        # <ref-list>), and any top-level bibliography becomes ref-lists.
        class BackTransformer <
          Metanorma::Document::Sts::Transformer::BackTransformer
          APP_ITEM_SLOTS = {
            ::Sts::NisoSts::Paragraph => :paragraph,
            ::Sts::NisoSts::List => :list,
            ::Sts::NisoSts::Figure => :fig,
            ::Sts::TbxIsoTml::TableWrap => :table_wrap,
            ::Sts::NisoSts::NonNormativeNote => :non_normative_note,
            ::Sts::NisoSts::NonNormativeExample => :non_normative_example,
            ::Sts::NisoSts::Preformat => :preformat,
            ::Sts::NisoSts::DispQuote => :disp_quote,
            ::Sts::NisoSts::Section => :sec,
            ::Sts::NisoSts::TermSection => :term_sec,
            ::Sts::NisoSts::ReferenceList => :ref_list,
            ::Sts::NisoSts::DefList => :def_list,
            ::Sts::NisoSts::DisplayFormula => :disp_formula,
          }.freeze

          def transform(source)
            app_group = build_app_group(source)
            ref_lists = build_bibliography(source)
            Metanorma::Document::Sts::Transformer::ModelBuilder.back(
              app_group: app_group, ref_list: ref_lists,
            )
          end

          private

          def build_app_group(source)
            return nil if source.annexes.empty?

            apps = source.annexes.map { |annex| transform_annex(annex) }
            Metanorma::Document::Sts::Transformer::ModelBuilder.app_group(
              app: apps,
            )
          end

          def transform_annex(annex)
            autonum = annex.autonum.to_s.strip
            sts_id = id_generator.id_for_annex(
              annex, autonum.empty? ? nil : autonum
            )
            obligation = annex_obligation(annex)
            ::Sts::NisoSts::App.new do |app|
              assign_app_attributes(app, annex, autonum, sts_id, obligation)
              append_annex_content(app, annex)
            end
          end

          def assign_app_attributes(app, annex, autonum, sts_id, obligation)
            app.id = sts_id if sts_id
            app.content_type = annex_content_type(obligation) if obligation
            label = annex_label(autonum, sts_id)
            app.label = ::Sts::NisoSts::Label.new(content: [label]) if label
            app.annex_type = "(#{obligation})" if obligation
            append_title(app, annex)
          end

          def append_title(app, annex)
            title = annex.title ? text_of(annex.title) : ""
            return if title.empty?

            app.title = ::Sts::NisoSts::Title.new(content: [title])
          end

          def append_annex_content(app, annex)
            Array(section_transformer.content_of(annex)).each do |item|
              append_item(app, item)
            end
            append_references(app, annex)
          end

          def append_references(app, annex)
            Array(annex.references).each do |references|
              append_reference_content(app, references)
            end
          end

          def append_reference_content(app, references)
            Array(references.p).each do |para|
              app.paragraph paragraph_transformer.transform(para)
            end
            return if Array(references.references).empty?

            app.ref_list reference_transformer
              .transform_annex_references(references)
          end

          def append_item(app, item)
            slot = APP_ITEM_SLOTS.find { |klass, _| item.is_a?(klass) }&.last
            app.public_send(slot, item) if slot
          end

          def build_bibliography(source)
            return [] if source.bibliography.empty?

            source.bibliography.map do |references|
              reference_transformer.transform_section(references)
            end
          end

          def annex_obligation(annex)
            obligation = annex.obligation.to_s.strip
            return obligation unless obligation.empty?

            references_obligation(annex)
          end

          def references_obligation(annex)
            references = Array(annex.references).find do |section|
              !section.obligation.to_s.strip.empty?
            end
            references ? references.obligation.to_s.strip : nil
          end

          def annex_content_type(obligation)
            obligation == "normative" ? "norm-annex" : "inform-annex"
          end

          def annex_label(autonum, sts_id)
            letter = autonum
            letter = sts_id.to_s.delete_prefix("sec_") if letter.empty?
            return nil if letter.empty?

            "Annex #{letter}"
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
