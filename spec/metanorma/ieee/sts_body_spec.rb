# frozen_string_literal: true

require "spec_helper"
require "metanorma/ieee/sts"
require_relative "../../support/ieee_sts_fixtures"

RSpec.describe Metanorma::Ieee::Sts do
  def fixtures
    Metanorma::Ieee::StsFixtures
  end

  def all_sections(name)
    fixtures.all_sections(fixtures.standard(name).body.sec)
  end

  def term_displays(name)
    all_sections(name).sum do |section|
      Array(section.term_sec).sum { |ts| Array(ts.term_display).size }
    end
  end

  def top_titles(name)
    Array(fixtures.standard(name).body.sec)
      .map { |section| fixtures.section_title(section) }
  end

  def apps(name)
    fixtures.standard(name).back.app_group.first.app
  end

  def expect_front_structure_for_samples
    %w[1636.1 2830 p2830_d1].each do |name|
      expect_front_notes(name)
      expect_front_sections(name)
      expect_participants_and_intro(name)
      expect_front_intro(name)
      expect_front_counts(name)
    end
  end

  def expect_front_notes(name)
    expect(fixtures.standard(name).front.notes.size).to eq(1)
  end

  def expect_front_sections(name)
    front = fixtures.standard(name).front
    expect(front.sec.map(&:sec_type)).to eq(["participants1", nil])
  end

  def expect_participants_and_intro(name)
    front = fixtures.standard(name).front
    expect(front.sec.first.sec.size).to eq(3)
  end

  def expect_front_intro(name)
    front = fixtures.standard(name).front
    expect(front.sec.last.id).to eq("front-intro1")
  end

  def expect_front_counts(name)
    meta = fixtures.standard(name).front.std_meta
    expect(meta.counts).to be_a(Sts::IeeeSts::Counts)
  end

  def expect_warning_sec(name)
    expect(fixtures.standard(name).body.sec.first.sec_type).to eq("warning")
  end

  def expected_1636_titles
    [
      "IMPORTANT NOTICE",
      "Overview",
      "Normative references",
      "Definitions, acronyms and abbreviations",
      "Test results and session information",
      "Conformance",
      "Extensibility",
      "Precedence",
      "TestResults schema",
    ]
  end

  def expect_1636_titles
    expect(top_titles("1636.1")).to eq(expected_1636_titles)
  end

  def expect_1636_normative_references
    normative = fixtures.section_titled(
      fixtures.standard("1636.1").body.sec, "Normative references"
    )
    expect(normative.list.map(&:list_content))
      .to eq(["normative-references"])
  end

  def expect_1636_normative_items
    normative = fixtures.section_titled(
      fixtures.standard("1636.1").body.sec, "Normative references"
    )
    expect(normative.list.first.list_item.size).to eq(5)
  end

  def expect_1636_terms
    expect(term_displays("1636.1")).to eq(11)
  end

  def expect_1636_tables
    expect(all_sections("1636.1").sum { |s| Array(s.table_wrap).size })
      .to eq(19)
  end

  def expect_1636_apps
    expect(apps("1636.1").map(&:content_type))
      .to eq(%w[norm-annex inform-annex])
  end

  def expect_1636_annex_types
    expect(apps("1636.1").map { |app| app.annex_type.content.join })
      .to eq(["(normative)", "(informative)"])
  end

  def expect_1636_annex_refs
    expect(apps("1636.1").last.ref_list.first.ref.size).to eq(9)
  end

  def expect_1636_counts
    counts = fixtures.standard("1636.1").front.std_meta.counts
    expect(counts.table_count.count).to eq("19")
  end

  def expect_1636_ref_count
    counts = fixtures.standard("1636.1").front.std_meta.counts
    expect(counts.ref_count.count).to eq("9")
  end

  def expect_1636_body
    expect_warning_sec("1636.1")
    expect_1636_titles
    expect_1636_normative_references
    expect_1636_normative_items
    expect_1636_terms
    expect_1636_tables
    expect_1636_apps
    expect_1636_annex_types
    expect_1636_annex_refs
    expect_1636_counts
    expect_1636_ref_count
  end

  def expected_2830_titles
    [
      "IMPORTANT NOTICE",
      "Overview",
      "Normative references",
      "Definitions, acronyms, and abbreviations",
      "General overview",
      "Technical framework",
      "Technical requirements for shared machine learning system",
      "Security requirements for sharing machine learning system",
    ]
  end

  def expect_2830_titles(name)
    expect(top_titles(name)).to eq(expected_2830_titles)
  end

  def expect_2830_terms(name)
    expect(term_displays(name)).to eq(6)
  end

  def expect_2830_figures(name)
    expect(all_sections(name).sum { |s| Array(s.fig).size }).to eq(2)
  end

  def expect_2830_lists(name)
    expect(all_sections(name).sum { |s| Array(s.list).size }).to eq(15)
  end

  def expect_2830_annex_count(name)
    expect(apps(name).size).to eq(1)
  end

  def expect_2830_annex_type(name)
    expect(apps(name).first.content_type).to eq("inform-annex")
  end

  def expect_2830_annex_obligation(name)
    expect(apps(name).first.annex_type.content.join).to eq("(informative)")
  end

  def expect_2830_annex_title(name)
    expect(apps(name).first.title.content.join)
      .to eq("TEE-based shared machine learning application scenarios")
  end

  def expect_2830_annex_secs(name)
    expect(apps(name).first.sec.size).to eq(3)
  end

  def expect_2830_fig_count(name)
    expect(fixtures.standard(name).front.std_meta.counts.fig_count.count)
      .to eq("2")
  end

  def expect_2830_contrib_counts(name)
    groups = fixtures.standard(name).front.std_meta.contrib_group
    expect(groups.map { |g| Array(g.contrib).size }).to eq([29, 17, 26])
  end

  def expect_2830_body(name)
    expect_warning_sec(name)
    expect_2830_titles(name)
    expect_2830_terms(name)
    expect_2830_figures(name)
    expect_2830_lists(name)
    expect_2830_annex_count(name)
    expect_2830_annex_type(name)
    expect_2830_annex_obligation(name)
    expect_2830_annex_title(name)
    expect_2830_annex_secs(name)
    expect_2830_fig_count(name)
    expect_2830_contrib_counts(name)
  end

  describe "body structure of the IEEE STS samples" do
    it "builds the front notes, participants and intro for every sample" do
      expect_front_structure_for_samples
    end

    it "1636.1: emits the warning, definitions term-sec, normative " \
       "reference list and annex bibliography" do
      expect_1636_body
    end

    %w[2830 p2830_d1].each do |name|
      it "#{name}: emits the definitions term-sec, figures and annex" do
        expect_2830_body(name)
      end
    end
  end
end
