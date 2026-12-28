# frozen_string_literal: true

require_relative "ieee_sts_parity"

module Metanorma
  module Ieee
    # Memoized conversions of the IEEE STS sample presentation fixtures
    # (one full transform per sample per spec run) and their structural
    # parity indexes.
    module StsFixtures
      module_function

      def fixture_path(name)
        File.expand_path(
          "../fixtures/ieee/#{name}/document.presentation.xml", __dir__
        )
      end

      def presentation(name)
        File.read(fixture_path(name))
      end

      def xml(name)
        @xml ||= {}
        @xml[name] ||= Metanorma::Ieee::Sts.convert(presentation(name))
      end

      def standard(name)
        @standard ||= {}
        @standard[name] ||= ::Sts::IeeeSts::Standard.from_xml(xml(name))
      end

      def index(name)
        @index ||= {}
        @index[name] ||= StsParity.index(xml(name))
      end

      def reference_xml
        File.read(
          File.expand_path("../fixtures/ieee/1127/1127-2013.xml", __dir__),
        )
      end

      def reference_index
        @reference_index ||= StsParity.index(reference_xml)
      end

      # Every section in a section tree, depth-first.
      def all_sections(sections)
        Array(sections).flat_map do |section|
          [section] + all_sections(section.sec)
        end
      end

      def section_title(section)
        Array(section.title&.content).join
      end

      def section_titled(sections, title)
        Array(sections).find { |section| section_title(section) == title }
      end
    end
  end
end
