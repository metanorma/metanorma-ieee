# frozen_string_literal: true

require "spec_helper"
require "metanorma/ieee/sts"

module Metanorma
  module Ieee
    # Memoized conversion of the 1127 presentation XML once per spec run:
    # the full document transform is expensive to repeat per example.
    module StsSpecFixtures
      module_function

      def presentation_path
        File.expand_path(
          "../../fixtures/ieee/1127/document.presentation.xml", __dir__
        )
      end

      def reference_path
        File.expand_path("../../fixtures/ieee/1127/1127-2013.xml", __dir__)
      end

      def presentation
        @presentation ||= File.read(presentation_path)
      end

      def xml
        @xml ||= Metanorma::Ieee::Sts.convert(presentation)
      end

      def standard
        @standard ||= ::Sts::IeeeSts::Standard.from_xml(xml)
      end

      def reference
        @reference ||=
          ::Sts::IeeeSts::Standard.from_xml(File.read(reference_path))
      end
    end
  end
end

RSpec.describe Metanorma::Ieee::Sts do
  def standard
    Metanorma::Ieee::StsSpecFixtures.standard
  end

  def meta
    standard.front.std_meta
  end

  def ref_meta
    Metanorma::Ieee::StsSpecFixtures.reference.front.std_meta
  end

  def xml
    Metanorma::Ieee::StsSpecFixtures.xml
  end

  def full_title
    "IEEE Guide for the Design, Construction, and Operation of " \
      "Electric Power Substations for Community Acceptance and " \
      "Environmental Compatibility"
  end

  def title_text(meta_model)
    meta_model.title_wrap.first.main.content.join
  end

  def abstract_text(meta_model)
    meta_model.abstract.first.paragraph.first.content.join
  end

  def std_id_value(meta_model, type)
    meta_model.std_ident.std_id_group.std_id
      .find { |item| item.std_id_type == type }&.content
  end

  def normalize_space(text)
    text.to_s.gsub(/[\s\u00A0]+/, " ").strip
  end

  def keyword_values(meta_model)
    meta_model.kwd_group.first.kwd.map do |kwd|
      normalize_space(kwd.content).gsub("(TM)", "™")
    end
  end

  def isbn_pairs(meta_model)
    meta_model.std_ident.isbn.map do |item|
      [item.publication_format, item.specific_use, item.content.join]
    end
  end

  def product_pairs(meta_model)
    meta_model.product_num.map do |number|
      [number.publication_format, number.content]
    end
  end

  def publisher_name(meta_model)
    meta_model.publisher.publisher_name.first.content.join
  end

  def publisher_loc(meta_model)
    meta_model.publisher.publisher_loc.first.content.join
  end

  def approval_date(meta_model)
    meta_model.approval.approval_date.first
  end

  def std_xref_first(meta_model)
    meta_model.std_xref.first
  end

  # ---- root ---------------------------------------------------------

  def expect_root_model
    expect(standard).to be_a(Sts::IeeeSts::Standard)
    expect(standard.dtd_version).to eq("IEEE-2.0")
  end

  def expect_root_revision
    expect(standard.revision).to eq("yes")
    expect(xml).to include("<standard")
  end

  def expect_root_namespaces
    expect(xml).to include('dtd-version="IEEE-2.0"')
    expect(xml).to include(
      'xmlns:ali="http://www.niso.org/schemas/ali/1.0/"',
    )
  end

  # ---- front matter -------------------------------------------------

  def expect_title
    expect(meta).to be_a(Sts::IeeeSts::StdMeta)
    expect(title_text(meta)).to eq(full_title)
  end

  def expect_std_ident_types
    ids = meta.std_ident.std_id_group.std_id
    expect(ids.map(&:std_id_type)).to include(
      "full", "std-num", "std-num-tm", "full-tm"
    )
  end

  def expect_std_ident_values
    expect(std_id_value(meta, "full")).to eq("IEEE Std 1127-2014")
    expect(std_id_value(meta, "std-num")).to eq("1127-2014")
  end

  def expect_std_ident_trademarks
    expect(std_id_value(meta, "std-num-tm")).to eq("1127™-2014")
    expect(std_id_value(meta, "full-tm")).to eq("IEEE Std 1127™-2014")
  end

  def expect_isbn_formats
    isbns = meta.std_ident.isbn
    expect(isbns.map(&:publication_format)).to eq(%w[online print])
    expect(isbns.map(&:specific_use)).to eq(%w[ISBN-13 ISBN-13])
  end

  def expect_isbn_content
    isbns = meta.std_ident.isbn
    expect(isbns.map { |item| item.content.join }).to eq(
      %w[978-0-7381-8880-5 978-0-7381-8881-2],
    )
  end

  def expect_product_numbers
    nums = meta.product_num
    expect(nums.map(&:publication_format)).to eq(%w[online print])
    expect(nums.map(&:content)).to eq(%w[STD98512 STDPD98512])
  end

  def expect_sponsor_committee
    expect(meta.std_sponsor.committee.first.content)
      .to eq("Substations Committee")
  end

  def expect_sponsor_society
    expect(meta.std_sponsor.society.first.content)
      .to eq("IEEE Power and Energy Society")
  end

  def expect_approval_date
    date = approval_date(meta)
    expect(date.iso_8601_date).to eq("2013-12-11")
    expect(date.date_type).to eq("received")
  end

  def expect_approval_parts
    date = approval_date(meta)
    expect(date.day.content.join).to eq("11")
    expect(date.month.content.join).to eq("December")
  end

  def expect_approval_year
    expect(approval_date(meta).year.content).to eq("2013")
  end

  def expect_approval_org
    expect(meta.approval.std_org_name.content)
      .to eq("IEEE-SA Standards Board")
  end

  def expect_pub_date
    expect(meta.pub_date.date_type).to eq("published")
    expect(meta.pub_date.iso_8601_date).to eq("2013-12-11")
  end

  def expect_pub_date_text
    expect(meta.pub_date.content).to eq("11 December 2013")
  end

  def expect_permissions_year
    expect(meta.permissions.first.copyright_year.first.content)
      .to eq("2014")
  end

  def expect_permissions_holder
    expect(meta.permissions.first.copyright_holder.first.content.join)
      .to eq("IEEE")
  end

  def expect_permissions_statement
    expect(meta.permissions.first.copyright_statement.first.content.join)
      .to include("Copyright © 2014")
  end

  def expect_abstract
    expect(meta.abstract.first.abstract_type).to eq("short")
    expect(abstract_text(meta))
      .to include("Significant community acceptance")
  end

  def expect_keyword_group
    group = meta.kwd_group.first
    expect(group.kwd_group_type).to eq("AuthorFree")
    expect(group.kwd.size).to eq(10)
  end

  def expect_keyword_values
    expect(keyword_values(meta)).to include("IEEE 1127™")
  end

  def expect_std_xref
    xref = std_xref_first(meta)
    expect(xref.type).to eq("revises")
    expect(normalize_space(xref.std_ref.value))
      .to eq("(Revision of IEEE Std 1127-1998)")
  end

  def expect_publisher_name
    expect(publisher_name(meta)).to eq(
      "The Institute of Electrical and Electronics Engineers, Inc.",
    )
  end

  def expect_publisher_loc
    expect(publisher_loc(meta)).to eq(
      "3 Park Avenue, New York, NY 10016-5997, USA",
    )
  end

  # ---- parse-back ---------------------------------------------------

  def expect_parse_back
    expect(standard).to be_a(Sts::IeeeSts::Standard)
    expect(title_text(standard.front.std_meta))
      .to start_with("IEEE Guide for the Design")
  end

  def expect_parse_back_xml
    expect(xml).to include("<std-meta>")
  end

  # ---- parity -------------------------------------------------------

  def expect_parity_title
    expect(title_text(meta)).to eq(title_text(ref_meta))
  end

  def expect_parity_abstract
    expect(abstract_text(meta)).to eq(abstract_text(ref_meta))
  end

  def expect_parity_keywords
    expect(keyword_values(meta)).to eq(keyword_values(ref_meta))
  end

  def expect_parity_isbns
    expect(isbn_pairs(meta)).to eq(isbn_pairs(ref_meta))
  end

  def expect_parity_products
    expect(product_pairs(meta)).to eq(product_pairs(ref_meta))
  end

  def expect_parity_publisher_name
    expect(publisher_name(meta)).to eq(publisher_name(ref_meta))
  end

  def expect_parity_publisher_loc
    expect(publisher_loc(meta)).to eq(publisher_loc(ref_meta))
  end

  def expect_parity_sponsor_committee
    expect(meta.std_sponsor.committee.first.content)
      .to eq(ref_meta.std_sponsor.committee.first.content)
  end

  def expect_parity_sponsor_society
    expect(meta.std_sponsor.society.first.content)
      .to eq(ref_meta.std_sponsor.society.first.content)
  end

  def expect_parity_approval_date
    expect(approval_date(meta).iso_8601_date)
      .to eq(approval_date(ref_meta).iso_8601_date)
  end

  def expect_parity_approval_type
    expect(approval_date(meta).date_type)
      .to eq(approval_date(ref_meta).date_type)
  end

  def expect_parity_approval_org
    expect(meta.approval.std_org_name.content)
      .to eq(ref_meta.approval.std_org_name.content)
  end

  def expect_parity_xref_type
    expect(std_xref_first(meta).type).to eq(std_xref_first(ref_meta).type)
  end

  def expect_parity_xref_ref
    expect(normalize_space(std_xref_first(meta).std_ref.value))
      .to eq(normalize_space(std_xref_first(ref_meta).std_ref.value))
  end

  def expect_std_id_input_values
    expect(std_id_value(meta, "full")).to eq("IEEE Std 1127-2014")
    expect(std_id_value(meta, "std-num")).to eq("1127-2014")
  end

  def expect_std_id_trademark
    expect(std_id_value(meta, "std-num-tm")).to eq("1127™-2014")
  end

  def expect_std_id_reference_shape
    expect(std_id_value(ref_meta, "full")).to eq("IEEE Std 1127-2013")
    expect(std_id_value(meta, "std-num").sub(/-\d{4}\z/, ""))
      .to eq(std_id_value(ref_meta, "std-num").sub(/-\d{4}\z/, ""))
  end

  def expect_parity_copyright_year
    expect(meta.permissions.first.copyright_year.first.content)
      .to eq(ref_meta.permissions.first.copyright_year.first.content)
  end

  def expect_parity_copyright_holder
    expect(meta.permissions.first.copyright_holder.first.content)
      .to eq(ref_meta.permissions.first.copyright_holder.first.content)
  end

  describe "IEEE-2.0 root" do
    it "emits the standard root with dtd-version and revision" do
      expect_root_model
      expect_root_revision
      expect_root_namespaces
    end
  end

  describe "front matter (<std-meta>)" do
    it "builds std-meta with the main title" do
      expect_title
    end

    it "builds std-ident/std-id-group values" do
      expect_std_ident_types
      expect_std_ident_values
      expect_std_ident_trademarks
    end

    it "builds isbn and product-num from scoped identifiers" do
      expect_isbn_formats
      expect_isbn_content
      expect_product_numbers
    end

    it "builds std-sponsor with committee and society" do
      expect_sponsor_committee
      expect_sponsor_society
    end

    it "builds approval and approval-date from the issued date" do
      expect_approval_date
      expect_approval_parts
      expect_approval_year
      expect_approval_org
    end

    it "builds pub-date from the issued date" do
      expect_pub_date
      expect_pub_date_text
    end

    it "builds permissions from the bibdata copyright" do
      expect_permissions_year
      expect_permissions_holder
      expect_permissions_statement
    end

    it "builds the abstract" do
      expect_abstract
    end

    it "builds the keyword group" do
      expect_keyword_group
      expect_keyword_values
    end

    it "records the revision relation as std-xref revises" do
      expect_std_xref
    end

    it "builds the publisher from the publisher contributor" do
      expect_publisher_name
      expect_publisher_loc
    end
  end

  describe "parse-back" do
    it "parses back with Standard.from_xml" do
      expect_parse_back
      expect_parse_back_xml
    end
  end

  describe "reference parity (IEEE Std 1127-2013 front matter)" do
    it "matches the reference title, abstract and keywords" do
      expect_parity_title
      expect_parity_abstract
      expect_parity_keywords
    end

    it "matches the reference isbns, product numbers and publisher" do
      expect_parity_isbns
      expect_parity_products
      expect_parity_publisher_name
      expect_parity_publisher_loc
    end

    it "matches the reference std-sponsor and approval" do
      expect_parity_sponsor_committee
      expect_parity_sponsor_society
      expect_parity_approval_date
      expect_parity_approval_type
    end

    it "matches the reference approval org and std-xref" do
      expect_parity_approval_org
      expect_parity_xref_type
      expect_parity_xref_ref
    end

    it "matches the reference std-id shape (input year 2014)" do
      expect_std_id_input_values
      expect_std_id_trademark
      expect_std_id_reference_shape
    end

    it "matches the reference copyright year and holder" do
      expect_parity_copyright_year
      expect_parity_copyright_holder
    end
  end
end
