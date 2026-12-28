# frozen_string_literal: true

require "nokogiri"

module Metanorma
  module Ieee
    # Structural parity index for IEEE STS documents. Indexes the parts
    # the IEEE STS v2.0 reference shares across editions — front
    # std-meta children, body sections (normalized label + title) with
    # per-section block-type counts, and the back ref-list/refs — and
    # diffs a generated document against the reference, ignoring ids
    # and edition wording.
    module StsParity
      BLOCK_KINDS = {
        "p" => "p",
        "list" => "list",
        "list-item" => "list-item",
        "table-wrap" => "table-wrap",
        "fig" => "fig",
        "disp-formula" => "disp-formula",
        "def-list" => "def-list",
        "boxed-text" => "boxed-text",
        "notes" => "notes",
        "non-normative-note" => "notes",
        "note" => "notes",
        "term-sec" => "term-sec",
      }.freeze

      SKIP_BLOCK_TAGS = %w[label title sec].freeze

      module_function

      def index(xml)
        document = Nokogiri::XML(xml, &:nonet)
        document.remove_namespaces!
        root = document.root
        {
          front: front_index(root),
          body: body_index(root),
          back: back_index(root),
        }
      end

      def diff(expected, actual)
        result = empty_diff
        diff_front(result, expected[:front], actual[:front])
        diff_body(result, expected[:body], actual[:body])
        diff_back(result, expected[:back], actual[:back])
        result
      end

      def report(diff)
        lines = summary_lines(diff)
        lines.concat(mismatch_lines(diff[:count_mismatches]))
        lines.join("\n")
      end

      def summary_lines(diff)
        [
          "missing kinds: #{describe(diff[:missing_kinds])}",
          "extra kinds: #{describe(diff[:extra_kinds])}",
          "missing sections: #{diff[:missing_sections].join(', ')}",
          "extra sections: #{diff[:extra_sections].join(', ')}",
          "count mismatches (#{diff[:count_mismatches].size}):",
        ]
      end

      def mismatch_lines(mismatches)
        mismatches.map do |item|
          "  #{item[:area]} #{item[:section]} #{item[:kind]}: " \
            "expected #{item[:expected]}, got #{item[:actual]}"
        end
      end

      def front_index(root)
        front = root.at_xpath("front")
        std_meta = front&.at_xpath("std-meta")
        {
          std_meta_children: child_names(std_meta),
          other_children: other_front_children(front),
          contrib_groups: contrib_groups(std_meta),
          notes_sections: notes_sections(front),
          lists: front_lists(front),
        }
      end

      def body_index(root)
        body = root.at_xpath("body")
        sections = []
        collect_sections(body, sections) if body
        sections
      end

      def back_index(root)
        back = root.at_xpath("back")
        {
          apps: count_xpath(back, ".//app"),
          ref_lists: count_xpath(back, ".//ref-list"),
          refs: count_xpath(back, ".//ref"),
        }
      end

      def empty_diff
        {
          missing_kinds: [],
          extra_kinds: [],
          missing_sections: [],
          extra_sections: [],
          count_mismatches: [],
        }
      end

      def child_names(node)
        node ? node.element_children.map(&:name) : []
      end

      def other_front_children(front)
        return [] unless front

        front.element_children.map(&:name).reject { |name| name == "std-meta" }
      end

      def contrib_groups(std_meta)
        return [] unless std_meta

        std_meta.xpath("contrib-group").map do |group|
          {
            content_type: group["content-type"].to_s,
            count: group.xpath("contrib").size,
          }
        end
      end

      def notes_sections(front)
        return 0 unless front

        notes = front.at_xpath("notes")
        count_xpath(notes, ".//sec")
      end

      def front_lists(front)
        return [] unless front

        front.xpath("sec//list").map do |list|
          {
            list_content: list["list-content"].to_s,
            count: list.xpath("list-item").size,
          }
        end
      end

      def collect_sections(parent, out)
        parent.element_children.each do |child|
          next unless child.name == "sec"

          out << section_index(child)
          collect_sections(child, out)
        end
      end

      def section_index(sec)
        {
          key: section_key(sec),
          sec_type: sec["sec-type"].to_s,
          blocks: block_counts(sec),
        }
      end

      def section_key(sec)
        sec_type = sec["sec-type"].to_s
        return "[#{sec_type}]" unless sec_type.empty?

        label = normalized_label(sec)
        title = normalized_title(sec)
        label.empty? ? title : "#{label} #{title}"
      end

      def normalized_label(sec)
        node = direct_child(sec, "label")
        node ? normalize_text(node.text).sub(/[.\s]+\z/, "") : ""
      end

      def normalized_title(sec)
        node = direct_child(sec, "title")
        node ? normalize_text(node.text) : ""
      end

      def normalize_text(text)
        text.to_s.gsub(/[\s ]+/, " ").strip
      end

      def direct_child(sec, name)
        sec.element_children.find { |child| child.name == name }
      end

      def block_counts(sec)
        counts = Hash.new(0)
        sec.element_children.each do |child|
          next if SKIP_BLOCK_TAGS.include?(child.name)

          count_blocks(child, counts)
        end
        counts.to_h
      end

      def count_blocks(node, counts)
        kind = BLOCK_KINDS[node.name]
        counts[kind] += 1 if kind
        node.element_children.each do |child|
          next if child.name == "sec"

          count_blocks(child, counts)
        end
      end

      def count_xpath(node, xpath)
        node ? node.xpath(xpath).size : 0
      end

      def describe(entries)
        return "none" if entries.empty?

        entries.map { |entry| "#{entry[:area]}: #{entry[:kind]}" }.join("; ")
      end

      def diff_front(result, expected, actual)
        diff_kind_counts(
          result,
          "front std-meta",
          expected[:std_meta_children],
          actual[:std_meta_children],
        )
        diff_kind_counts(
          result,
          "front",
          expected[:other_children],
          actual[:other_children],
        )
        diff_contrib_groups(
          result, expected[:contrib_groups], actual[:contrib_groups]
        )
        diff_count(
          result, "front", "notes sections",
          expected[:notes_sections], actual[:notes_sections]
        )
        diff_front_lists(result, expected[:lists], actual[:lists])
      end

      def diff_kind_counts(result, area, expected, actual)
        expected_counts = tally(expected)
        actual_counts = tally(actual)
        (expected_counts.keys | actual_counts.keys).sort.each do |kind|
          exp = expected_counts[kind] || 0
          act = actual_counts[kind] || 0
          record_kind_delta(
            result, scope_hash(area, kind), exp, act
          )
        end
      end

      def tally(names)
        names.tally
      end

      def diff_contrib_groups(result, expected, actual)
        diff_contrib_types(result, expected, actual)
        expected.zip(actual).each_with_index do |(exp, act), index|
          next unless exp && act

          diff_count(
            result, "front", "contrib-group[#{index}]",
            exp[:count], act[:count]
          )
        end
      end

      def diff_contrib_types(result, expected, actual)
        expected_types = expected.map { |group| group[:content_type] }
        actual_types = actual.map { |group| group[:content_type] }
        return if expected_types == actual_types

        result[:count_mismatches] << scope_hash(
          "front", "contrib-group types"
        ).merge(
          expected: expected_types.join(" | "),
          actual: actual_types.join(" | "),
        )
      end

      def diff_front_lists(result, expected, actual)
        diff_count(result, "front", "lists", expected.size, actual.size)
        expected.zip(actual).each_with_index do |(exp, act), index|
          next unless exp && act

          diff_count(result, "front", "list[#{index}]", exp[:count],
                     act[:count])
        end
      end

      def diff_body(result, expected, actual)
        actual_by_key = actual.to_h { |section| [section[:key], section] }
        expected.each do |section|
          diff_expected_section(result, section, actual_by_key)
        end
        expected_keys = expected.map { |section| section[:key] }
        actual.each do |section|
          next if expected_keys.include?(section[:key])

          result[:extra_sections] << section[:key]
        end
      end

      def diff_expected_section(result, section, actual_by_key)
        counterpart = actual_by_key[section[:key]]
        if counterpart.nil?
          result[:missing_sections] << section[:key]
        else
          diff_section(result, section, counterpart)
        end
      end

      def diff_section(result, expected, actual)
        kinds = expected[:blocks].keys | actual[:blocks].keys
        kinds.sort.each do |kind|
          exp = expected[:blocks][kind] || 0
          act = actual[:blocks][kind] || 0
          record_kind_delta(
            result,
            scope_hash("body", kind, expected[:key]),
            exp, act
          )
        end
      end

      def scope_hash(area, kind, section = "")
        { area: area, kind: kind, section: section }
      end

      def record_kind_delta(result, scope, expected, actual)
        if expected.positive? && actual.zero?
          result[:missing_kinds] << scope
        elsif expected.zero? && actual.positive?
          result[:extra_kinds] << scope
        elsif expected != actual
          result[:count_mismatches] << scope.merge(
            expected: expected, actual: actual,
          )
        end
      end

      def diff_count(result, area, kind, expected, actual)
        return if expected == actual

        result[:count_mismatches] << scope_hash(area, kind).merge(
          expected: expected, actual: actual,
        )
      end

      def diff_back(result, expected, actual)
        %i[apps ref_lists refs].each do |name|
          record_kind_delta(
            result, scope_hash("back", name.to_s),
            expected[name], actual[name]
          )
        end
      end
    end
  end
end
