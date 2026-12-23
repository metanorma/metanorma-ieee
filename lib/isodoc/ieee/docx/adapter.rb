# frozen_string_literal: true

require "metanorma-iso"
require "isodoc/iso/docx/adapter"
require "metanorma/standoc"

module IsoDoc
  module Ieee
    module Docx
      # IEEE DOCX output: the ISO adapter, reading the preface sections
      # that ISO documents do not have.
      class Adapter < IsoDoc::Iso::Docx::Adapter
        class Preface < Metanorma::Iso::Document::Sections::IsoPreface
          attribute :acknowledgements,
                    Metanorma::Standoc::Document::Sections::ContentSection

          xml do
            element "preface"
            ordered
            map_element "acknowledgements", to: :acknowledgements
          end
        end

        class Root < Metanorma::Iso::Document::Root
          attribute :preface, Preface
        end

        # The ISO "simple" template leaves ISO placeholders in the running
        # headers and footers, so IEEE uses "dis" for every stage.
        def initialize(template: :dis, **options)
          super
        end

        private

        def root_class
          Root
        end
      end
    end
  end
end
