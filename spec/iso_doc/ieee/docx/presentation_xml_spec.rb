# frozen_string_literal: true

require "spec_helper"
require "isodoc/ieee/docx/adapter"
require "nokogiri"

RSpec.describe IsoDoc::Ieee::Docx::PresentationXml do
  # A bibliography entry whose text carries the footnote +note+.
  def entry(note)
    <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/standoc">
        <bibliography><references><bibitem id="a">
          <formattedref>Title.<fn reference="1"><p>#{note}</p><fmt-fn-label><sup>1</sup></fmt-fn-label></fn></formattedref>
          <note type="Availability"><p>Sold at
            https://example.com/.</p></note>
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

  # A link with no text of its own is missing from the footnote.
  it "keeps the availability note whose link the footnote lost" do
    source = entry("Sold at .")
      .sub(%r{https://example.com/\.</p></note>},
           "<link target=\"https://example.com/\"/>.</p></note>")
    expect(notes(source).size).to eq(1)
  end
end
