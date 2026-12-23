# frozen_string_literal: true

require "spec_helper"
require "isodoc/ieee/docx/adapter"
require "nokogiri"
require "zip"

RSpec.describe IsoDoc::Ieee::Docx::Adapter do
  # The parts of the DOCX converted from +xml+.
  def convert(xml)
    Dir.mktmpdir do |dir|
      out = File.join(dir, "out.docx")
      described_class.new.convert(xml, out)
      Zip::File.open(out) do |zip|
        zip.glob("word/*.xml").to_h do |entry|
          [File.basename(entry.name, ".xml"),
           Nokogiri::XML(entry.get_input_stream.read)]
        end
      end
    end
  end

  # [style, text] of each paragraph.
  def paragraphs(part)
    part.xpath("//w:p").map do |p|
      [p.at_xpath("./w:pPr/w:pStyle/@w:val")&.value,
       p.xpath(".//w:t").map(&:text).join]
    end
  end

  def texts(parts, style)
    paragraphs(parts["document"]).filter_map { |s, t| t if s == style }
  end

  def attributes(parts, xpath)
    parts["document"].xpath(xpath).map(&:value)
  end

  converted = {}

  # Conversions are slow: examples share one per document.
  define_method(:shared) do |name, &xml|
    converted[name] ||= convert(xml.call)
  end

  def sample
    File.read("spec/fixtures/ieee/p987.6/document.presentation.xml")
  end

  def titled(xml, statement)
    xml.sub(%r{(<p class="zzSTDTitle1"[^>]*>).*?</p>}m, "\\1#{statement}</p>")
  end

  def all_texts(parts)
    paragraphs(parts["document"]).map(&:last)
  end

  context "with a draft standard", :aggregate_failures do
    def parts
      shared(:draft) { sample }
    end

    it "uses only styles it defines" do
      used = attributes(parts, "//w:pStyle/@w:val | //w:rStyle/@w:val")
      defined = parts["styles"].xpath("//w:style/@w:styleId").map(&:value)
      expect(used.uniq - defined).to be_empty
    end

    it "sets US Letter pages with numbered lines" do
      numbered = parts["document"].xpath("//w:sectPr")
        .map { |s| s.xpath("./w:lnNumType").size }
      expect(attributes(parts, "//w:pgSz/@w:w").uniq).to eq(["12240"])
      expect(numbered.uniq).to eq([1])
    end

    it "runs the header on every page, the title page included" do
      sections = parts["document"].xpath("//w:sectPr")
      expect(sections.map { |s| s.at_xpath("./w:headerReference") }).to all(be)
    end

    it "restarts footnotes in each section and repeats table headings" do
      expect(attributes(parts, "//w:footnotePr/w:numRestart/@w:val").uniq)
        .to eq(["eachSect"])
      expect(parts["document"].xpath("//w:trPr/w:tblHeader")).not_to be_empty
    end

    it "keeps the title statement on the cover and above the body" do
      statement = "Draft Standard for Recommended Practice for Preparing " \
                  "an IEEE Standards Draft"
      expect(texts(parts, "IEEEStdsTitle"))
        .to eq(["P987.6™/D3#{statement}", statement])
    end

    it "leads the abstract with its label" do
      expect(texts(parts, "IEEEStdsAbstractBody").first)
        .to start_with("Abstract: Key discussion points")
    end

    it "styles the introduction note and the notices" do
      expect(texts(parts, "IEEEStdsIntroduction").first)
        .to start_with("This introduction is not part of")
      expect(texts(parts, "IEEEStdsLevel1frontmatter")).to include(
        "Important Notices and Disclaimers Concerning IEEE Standards " \
        "Documents", "Participants"
      )
    end

    it "sets the balloting members in three columns" do
      expect(texts(parts, "IEEEStdsNamesList")).to include("Participant1")
      expect(attributes(parts, "//w:cols/@w:num")).to include("3")
    end

    it "prints each defined term once" do
      expect(texts(parts, "IEEEStdsDefinitions").grep(/\Acode set/))
        .to eq(["code set: See: coded character set."])
      expect(all_texts(parts)).not_to include("code set")
    end
  end

  it "names an amendment from its title statement, with contents" do
    xml = titled(sample, "Draft Amendment for Testing<br/>Amendment 2")
      .sub("<doctype>standard</doctype>", "<doctype>amendment</doctype>")

    parts = convert(xml)

    expect(texts(parts, "IEEEStdsTitle").first)
      .to eq("P987.6™/D3Draft Amendment for TestingAmendment 2")
    expect(texts(parts, "IEEEStdsLevel1frontmatter")).to include("Contents")
  end

  it "titles a published standard without draft marks", :aggregate_failures do
    parts = convert(titled(sample, "IEEE Standard for Testing")
      .sub("<stage-published>false", "<stage-published>true"))

    expect(texts(parts, "IEEEStdsTitle").first)
      .to eq("IEEE Standard for Testing")
    cover = parts["document"].at_xpath("//w:sectPr")
    expect(cover.xpath("./w:headerReference")).to be_empty
    expect(cover.xpath("./w:lnNumType")).not_to be_empty
  end

  context "with a white paper", :aggregate_failures do
    def parts
      shared(:white_paper) { white_paper }
    end

    def white_paper
      <<~XML
        <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="presentation" flavor="ieee">
          <bibdata type="standard">
            <title type="title-main" language="en">Testing</title>
            <status><stage>approved</stage></status>
            <ext><doctype>whitepaper</doctype></ext>
          </bibdata>
          <preface><clause type="toc" id="toc"><fmt-title>Contents</fmt-title></clause></preface>
          <sections>
            <p class="zzSTDTitle1">IEEE Whitepaper for Testing</p>
            <abstract id="a"><title>Abstract</title><p>A short abstract.</p></abstract>
            #{white_paper_clause}
          </sections>
        </metanorma>
      XML
    end

    def white_paper_clause
      <<~XML
        <clause id="b"><title>Background</title>
          <fmt-title>1.<tab/>Background</fmt-title>
          <ul id="u"><li><p>one</p></li></ul>
        </clause>
      XML
    end

    it "keeps the abstract the body sections carry" do
      expect(all_texts(parts)).to include("A short abstract.")
    end

    it "uses the white paper styles, without line numbers" do
      expect(texts(parts, "IEEESectionHeader").join).to include("Background")
      expect(texts(parts, "Bulletedlist")).to eq(["one"])
      expect(parts["document"].xpath("//w:lnNumType")).to be_empty
    end
  end
end
