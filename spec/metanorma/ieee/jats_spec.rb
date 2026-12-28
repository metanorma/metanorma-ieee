# frozen_string_literal: true

require "spec_helper"
require "niso/jats"

RSpec.describe Metanorma::Ieee::Jats do
  def fixture_path(name, file)
    File.expand_path("../../fixtures/ieee_jats/#{name}/#{file}", __dir__)
  end

  def parse(path)
    Niso::Jats::StandardsDocument.from_xml(File.read(path, encoding: "utf-8"))
  end

  def converted(name)
    xml = File.read(fixture_path(name, "document.presentation.xml"),
                    encoding: "utf-8")
    Niso::Jats::StandardsDocument.from_xml(described_class.convert(xml))
  end

  def golden(name)
    parse(fixture_path(name, "document.ieee.xml"))
  end

  def facts(document)
    meta = document.front.std_meta
    {
      root: root_attributes(document),
      designations: designations(meta),
      product_nums: product_nums(meta),
      isbns: isbns(meta),
      contrib_groups: contrib_groups(meta),
      key_titles: key_titles(meta),
      first_contributor: first_contributor(meta),
      sponsor: sponsor(meta),
      approval: approval(meta),
      publisher: publisher(meta),
      permissions: permissions(meta),
      counts: counts(meta),
    }
  end

  def expected_facts(reference, name)
    facts(reference).merge(
      contrib_groups: expected_contrib_groups(reference, name),
    )
  end

  # The committed 2830 golden predates the current presentation XML:
  # its Working Group group stops at the acknowledgement paragraph and
  # credits a contributor ("Cheng Hong") absent from the input. The
  # current presentation has one Working Group clause whose untyped
  # anchors yield a 46-contributor group followed by a 27-contributor
  # group.
  def expected_contrib_groups(reference, name)
    groups = contrib_groups(reference.front.std_meta)
    return groups unless name == "2830"

    [["Working Group", 46], groups[1], groups[2], groups[3]]
  end

  def root_attributes(document)
    [document.article_status, document.content_type, document.dtd_version,
     document.revision, document.std_status]
  end

  def designations(meta)
    meta.std_designation.map { |d| [d.content_type, d.content.to_s] }
  end

  def product_nums(meta)
    meta.product_num.map { |p| [p.publication_format, p.content.to_s] }
  end

  def isbns(meta)
    meta.isbn.map do |i|
      [i.publication_format, i.specific_use, i.content.to_s]
    end
  end

  def contrib_groups(meta)
    meta.contrib_group.map { |g| [g.content_type, g.contrib.size] }
  end

  def key_titles(meta)
    group = meta.std_title_group
    [group.std_main_title.content, group.std_full_title.content]
  end

  def first_contributor(meta)
    group = Array(meta.contrib_group).first
    return nil unless group

    contrib = Array(group.contrib).first
    return nil unless contrib

    name_info(contrib) || contrib.contrib_type
  end

  def name_info(contrib)
    alternative = Array(contrib.name_alternatives).first
    return nil unless alternative

    name = Array(alternative.string_name).first
    return nil unless name

    [names_text(name.given_names), names_text(name.surname)]
  end

  def names_text(names)
    Array(names).map(&:content).join
  end

  def sponsor(meta)
    entry = meta.std_sponsor
    return nil unless entry

    [entry.committee.map(&:content).join, entry.society.map(&:content).join]
  end

  def approval(meta)
    entry = Array(meta.approval).first
    return nil unless entry

    date = Array(entry.approval_date).first
    approval_date_facts(date) + [entry.stds_body.map(&:content).join]
  end

  def approval_date_facts(date)
    return [nil] * 5 unless date

    [date.date_type, date.iso_8601_date, date.day&.content,
     date.month&.content, date.year&.content]
  end

  def publisher(meta)
    entry = meta.publisher
    return nil unless entry

    [entry.publisher_name.map { |n| n.content.join }.join,
     entry.publisher_loc.map { |l| l.content.join }.join]
  end

  def permissions(meta)
    entry = meta.permissions
    return nil unless entry

    [entry.copyright_year.map(&:content),
     entry.copyright_holder.map { |h| h.content.join },
     present?(entry.copyright_statement),
     present?(entry.license)]
  end

  def present?(collection)
    !collection.to_a.empty?
  end

  def counts(meta)
    entry = meta.counts
    return nil unless entry

    [entry.fig_count&.count, entry.table_count&.count,
     entry.equation_count&.count, entry.ref_count&.count]
  end

  %w[1127 1636.1 2830 p2830_d1].each do |name|
    describe "sample #{name}" do
      let(:document) { converted(name) }
      let(:reference) { golden(name) }

      it "matches the golden structural facts" do
        expect(facts(document)).to eq(expected_facts(reference, name))
      end
    end
  end
end
