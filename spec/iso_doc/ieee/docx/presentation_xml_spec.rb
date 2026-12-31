# frozen_string_literal: true

require "spec_helper"
require "metanorma/ieee/docx/adapter"
require "nokogiri"

RSpec.describe Metanorma::Ieee::Docx::PresentationXml do
  # A bibliography entry whose text carries +footnote+, and whose
  # availability note reads +note+.
  def entry(footnote, note = "Sold at\n https://example.com/.")
    <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/standoc">
        <bibliography><references><bibitem id="a">
          <formattedref>Title.<fn reference="1"><p>#{footnote}</p><fmt-fn-label><sup>1</sup></fmt-fn-label></fn></formattedref>
          <note type="Availability"><p>#{note}</p></note>
        </bibitem></references></bibliography>
      </metanorma>
    XML
  end

  def notes(source)
    Nokogiri::XML(described_class.adjust(source))
      .xpath("//*[local-name()='note']")
  end

  it "drops the availability note a footnote of the entry prints" do
    expect(notes(entry("Sold at https://example.com/."))).to be_empty
  end

  it "keeps the availability note beside an unrelated footnote" do
    expect(notes(entry("The title has changed.")).size).to eq(1)
  end

  # The footnote copies a link's text, not where it leads.
  it "keeps the availability note whose link the footnote lost" do
    link = "<link target=\"https://example.com/\""
    bare = entry("Sold at .", "Sold at #{link}/>.")
    named = entry("Available online.", "Available #{link}>online</link>.")
    expect([notes(bare).size, notes(named).size]).to eq([1, 1])
  end

  it "drops the availability note whose link the footnote spells out" do
    note = "Sold at <link target=\"https://example.com/\">" \
           "https://example.com/</link>."
    expect(notes(entry("Sold at https://example.com/.", note))).to be_empty
  end
end
