# frozen_string_literal: true

require "nokogiri"

module IsoDoc
  module Ieee
    module Docx
      # Adjusts IEEE Presentation XML to what the ISO document model reads.
      module PresentationXml
        DESIGNATIONS = %w[preferred admitted deprecates].freeze
        # A definition that opens with the term itself.
        HEADED = "./*[local-name()='fmt-definition']" \
                 "/*/*[local-name()='semx'][@element='preferred']"

        module_function

        def adjust(source)
          xml = Nokogiri::XML(source, &:huge)
          changes = [abstract_moved?(xml), single_term_headings?(xml)]
          changes.any? ? xml.to_xml : source
        end

        # White papers carry the abstract among the body sections, which the
        # ISO model does not read there.
        def abstract_moved?(xml)
          abstract = xml.at(child("sections", "abstract"))
          preface = xml.at("/*/*[local-name()='preface']")
          return false unless abstract && preface

          preface.add_child(abstract)
          true
        end

        # IEEE Presentation XML opens a term's definition with the term and
        # its synonyms, so the separate designations would print them twice.
        def single_term_headings?(xml)
          terms = xml.xpath("//*[local-name()='term']")
            .select { |term| term.at_xpath(HEADED) }
          terms.each { |term| remove_designations(term) }
          !terms.empty?
        end

        def child(parent, name)
          "/*/*[local-name()='#{parent}']/*[local-name()='#{name}']"
        end

        def remove_designations(term)
          DESIGNATIONS.each do |name|
            term.xpath("./*[local-name()='#{name}' or " \
                       "local-name()='fmt-#{name}']").each(&:remove)
          end
        end
      end
    end
  end
end
