# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      # Wrapper around the parsed IEEE presentation document model
      # (`Metanorma::Ieee::Document::Root`). Exposes the typed slices the
      # transformer steps need.
      class SourceDocument
        attr_reader :typed_root

        def self.parse(input)
          xml = input.is_a?(String) ? input : input.to_s
          new(Metanorma::Ieee::Document::Root.from_xml(xml))
        end

        # Reader entry point compatible with the metanorma-core
        # document_transformers contract.
        def self.from_xml(input)
          parse(input)
        end

        def initialize(typed_root)
          @typed_root = typed_root
        end

        def bibdata
          typed_root.bibdata
        end

        def preface
          typed_root.preface
        end

        def sections
          typed_root.sections
        end

        def annexes
          Array(typed_root.annex)
        end

        def bibliography
          typed_root.bibliography
        end

        def boilerplate
          typed_root.boilerplate
        end

        def metanorma_extension
          typed_root.metanorma_extension
        end

        def semantic_metadata
          metanorma_extension&.semantic_metadata
        end

        # ---- bibdata slices ------------------------------------------

        def doc_identifiers
          Array(bibdata&.doc_identifier)
        end

        def titles
          items(bibdata&.titles)
        end

        def contributors
          Array(bibdata&.contributor)
        end

        def dates
          Array(bibdata&.date)
        end

        def relations
          Array(bibdata&.relation)
        end

        def abstracts
          Array(bibdata&.abstract)
        end

        def keywords
          Array(bibdata&.keyword)
        end

        def copyright
          Array(bibdata&.copyright).first
        end

        def status
          bibdata&.status
        end

        def ext
          bibdata&.ext
        end

        def language
          langs = Array(bibdata&.language)
          current = langs.find { |l| l.current.to_s == "true" } || langs.first
          value = current&.value.to_s
          value.empty? ? "en" : value
        end

        # ---- convenience lookups -------------------------------------

        def doc_identifier(type:, scope: :none)
          doc_identifiers.find do |id|
            same_scope = scope == :none ? id.scope.nil? : id.scope == scope
            id.type == type && same_scope
          end
        end

        def title(type)
          titles.find { |t| title_type(t) == type }
        end

        def date(type)
          dates.find { |d| d.type == type }
        end

        def status_stage
          stages = Array(status&.stage)
          stages.map { |stage| stage_value(stage) }.join(" ").strip
        end

        def contributor_organization(role_type)
          entry = contributors.find do |c|
            Array(c.role).any? { |r| r.type == role_type }
          end
          entry&.organization
        end

        def publisher_organization
          contributor_organization("publisher")
        end

        def authorizer_organization
          contributor_organization("authorizer")
        end

        def subdivision_name(organization, type)
          sub = Array(organization&.subdivision).find { |s| s.type == type }
          return nil unless sub

          Transformer::RenderedTextExtractor.text_of(sub.name)
        end

        def title_text(type)
          title = title(type)
          title && Transformer::RenderedTextExtractor.text_of(title)
        end

        def date_iso(date)
          return nil unless date

          node = date.on || date.from || date.to
          first_present(node&.content, node&.text, date.text).strip
        end

        def first_present(*values)
          values.map(&:to_s).find { |v| !v.empty? }.to_s
        end

        def publisher_abbreviation
          org = publisher_organization
          org&.abbreviation.to_s
        end

        def copyright_year
          from = copyright&.from
          return nil unless from

          content = from.content.to_s.strip
          content.empty? ? from.text.to_s.strip : content
        end

        def copyright_owner_abbreviation
          owners = Array(copyright&.owner)
          org = owners.first&.organization
          org&.abbreviation.to_s.strip
        end

        def owner_name_text
          owners = Array(copyright&.owner)
          org = owners.first&.organization
          org && Transformer::RenderedTextExtractor.text_of(org.name)
        end

        private

        def items(value)
          value = value.items if value.is_a?(Lutaml::Model::Collection)
          Array(value)
        end

        def title_type(title)
          title._type
        end

        def stage_value(stage)
          value = stage.value
          value.is_a?(Array) ? value.join : value.to_s
        end
      end
    end
  end
end
