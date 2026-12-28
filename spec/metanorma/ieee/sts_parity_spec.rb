# frozen_string_literal: true

require "spec_helper"
require "metanorma/ieee/sts"
require_relative "../../support/ieee_sts_fixtures"

RSpec.describe Metanorma::Ieee::StsParity do
  def fixtures
    Metanorma::Ieee::StsFixtures
  end

  def diff
    described_class.diff(fixtures.reference_index, fixtures.index("1127"))
  end

  def mismatch(area, section, kind, expected, actual)
    {
      area: area,
      section: section,
      kind: kind,
      expected: expected,
      actual: actual,
    }
  end

  def expect_no_missing_kinds
    expect(diff[:missing_kinds]).to be_empty
  end

  def expect_no_extra_kinds
    expect(diff[:extra_kinds]).to be_empty
  end

  def expect_no_missing_sections
    expect(diff[:missing_sections]).to be_empty
  end

  def expect_edition_extra_sections
    expect(diff[:extra_sections]).to eq(["1.4 Word usage"])
  end

  def expect_std_meta_children_match
    expect(fixtures.index("1127")[:front][:std_meta_children])
      .to eq(fixtures.reference_index[:front][:std_meta_children])
  end

  def expect_front_other_children_match
    expect(fixtures.index("1127")[:front][:other_children])
      .to eq(fixtures.reference_index[:front][:other_children])
  end

  def expect_front_other_children_kinds
    expect(fixtures.index("1127")[:front][:other_children])
      .to eq(%w[notes sec sec])
  end

  def expect_back_counts_match
    expect(fixtures.index("1127")[:back])
      .to eq(fixtures.reference_index[:back])
  end

  def expect_back_exact_counts
    expect(fixtures.index("1127")[:back]).to eq(
      apps: 1, ref_lists: 1, refs: 25,
    )
  end

  def edition_count_deltas
    [
      mismatch("front", "", "contrib-group[1]", 68, 67),
      mismatch("front", "", "notes sections", 11, 13),
      mismatch("front", "", "list[2]", 68, 67),
      mismatch("body", "[warning]", "p", 2, 1),
      mismatch("body", "6.1.3 Fences and walls", "p", 4, 5),
      mismatch("body", "6.2.2.2 Ambient noise levels", "p", 5, 6),
      mismatch(
        "body", "6.2.2.3 Attenuation of noise with distance", "p", 18, 17
      ),
      mismatch("body", "6.2.3.7 Barriers or walls", "def-list", 3, 1),
      mismatch("body", "6.2.3.7 Barriers or walls", "disp-formula", 5, 2),
      mismatch("body", "6.2.3.7 Barriers or walls", "p", 17, 16),
    ]
  end

  def expect_edition_count_deltas
    expect(diff[:count_mismatches]).to match_array(edition_count_deltas)
  end

  def officer_lists(index)
    index[:front][:lists].select do |list|
      list[:list_content] == "officers"
    end
  end

  def expect_officer_lists_match
    expect(officer_lists(fixtures.index("1127")))
      .to eq(officer_lists(fixtures.reference_index))
  end

  def list_contents(index)
    index[:front][:lists].map { |list| list[:list_content] }
  end

  def expect_list_content_kinds_match
    expect(list_contents(fixtures.index("1127")))
      .to eq(list_contents(fixtures.reference_index))
  end

  describe "IEEE Std 1127 generated vs the official IEEE STS v2.0 reference" do
    it "carries every block kind the reference carries, and no others" do
      expect_no_missing_kinds
      expect_no_extra_kinds
    end

    it "matches every reference body section (2014 adds Clause 1.4)" do
      expect_no_missing_sections
      expect_edition_extra_sections
    end

    it "matches the reference std-meta children in kind and order" do
      expect_std_meta_children_match
    end

    it "matches the reference front notes and two front sections" do
      expect_front_other_children_match
      expect_front_other_children_kinds
    end

    it "matches the reference back annex, ref-list and ref counts" do
      expect_back_counts_match
      expect_back_exact_counts
    end

    it "accounts for every count difference as an edition delta" do
      expect_edition_count_deltas
    end

    it "matches the reference front officer lists" do
      expect_list_content_kinds_match
      expect_officer_lists_match
    end
  end
end
