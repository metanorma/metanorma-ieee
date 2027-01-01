# frozen_string_literal: true

# Self-contained: avoids the gem spec_helper's heavier requires.
require "bundler/setup"
require "metanorma/ieee/document"
require "metanorma/ieee/html"
require "metanorma/html/generator"
require "moxml"

RSpec.describe "IEEE HTML cover" do
  def xml(doctype:, bibdata:)
    <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" \
type="presentation" flavor="ieee">
        <bibdata type="standard">
          <title language="en" type="title-main">Widgets</title>
          #{bibdata}
          <ext><doctype>#{doctype}</doctype>
            <structuredidentifier><docnumber>1</docnumber>
              <amendment>3</amendment><corrigendum>2</corrigendum>
            </structuredidentifier></ext>
        </bibdata>
        <sections><clause id="_c1"><title>Scope</title></clause></sections>
      </metanorma>
    XML
  end

  let(:facts) do
    <<~XML
      <date type="ieee-sasb-approved"><on>2026-05-06</on></date>
      <date type="ieee-sasb-approved" format="ddMMMyyyy"><on>06 May 2026</on></date>
      <date type="updated"><on>2026-08-09</on></date>
      <date type="updated" format="ddMMMyyyy"><on>09 Aug 2026</on></date>
      <date type="updated"><on>2026-08-09</on></date>
      <date type="updated" format="ddMMMyyyy"><on>09 Aug 2026</on></date>
      <contributor><role type="authorizer"><description>committee</description></role><organization><name>IEEE</name>
        <subdivision type="Society"><name>Widget Society</name></subdivision>
        <subdivision type="Committee"><name>Widget Committee</name></subdivision>
      </organization></contributor>
      <status><stage>approved</stage></status>
      <keyword><vocab>widget</vocab></keyword>
      <keyword><vocab>gadget</vocab></keyword>
    XML
  end

  def cover(doctype: "standard", bibdata: facts)
    model = Metanorma::Ieee::Document::Root
      .from_xml(xml(doctype: doctype, bibdata: bibdata))
    html = Metanorma::Html::Generator.generate(model)
    from = html.index('<div class="title-section', html.index("<main"))
    part = html[from...html.index('<hr class="cover-separator"', from)]
    Moxml.new.parse("<cover>#{part}</cover>").root.text.split.join(" ")
  end

  it "shows the title page lines, each date once" do
    text = cover

    expect(text).to include(
      "Widgets Amendment 3 Corrigenda 2 Developed by the Widget Committee " \
      "of the IEEE Widget Society Approved 06 May 2026 " \
      "IEEE SA Standards Board",
    )
    expect(text.scan("09 Aug 2026").size).to eq(1)
    expect(text).not_to include("2026-08-09")
    expect(text).not_to match(/sasb/i)
    expect(text).to end_with("Descriptors: widget, gadget")
  end

  it "leaves out each line whose value is missing" do
    text = cover(bibdata: <<~XML)
      <date type="ieee-sasb-approved" format="text"><on>&lt;Date Approved&gt;</on></date>
    XML

    expect(text).to include("IEEE SA Standards Board")
    expect(text).not_to match(/Developed by|of the|Approved|Descriptors/)
  end

  it "gives a white paper no development or approval lines" do
    text = cover(doctype: "whitepaper")

    expect(text).to include("Widget Society", "Descriptors: widget, gadget")
    expect(text).not_to match(/Developed by|Standards Board|Approved 06/)
  end
end
