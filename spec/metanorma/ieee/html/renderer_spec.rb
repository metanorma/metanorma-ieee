# frozen_string_literal: true

require "bundler/setup"
require "metanorma/ieee/document"
require "metanorma/ieee/html"
require "metanorma/html/generator"

RSpec.describe Metanorma::Ieee::Html::Renderer do
  let(:xml) do
    <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="presentation" flavor="ieee">
        <bibdata type="standard"><title>IEEE Test</title></bibdata>
        <sections><clause id="_c1" obligation="normative">
          <title>Participants</title>
          <p id="_p0">Before the list.</p>
          <p id="_h1" type="officeorgrepmemberhdr">Name<tab/>Organization</p>
          <p id="_m1" type="officeorgrepmember">Ann Lee<tab/>Example <em>Corp</em></p>
          <p id="_m2" type="officeorgrepmember">Bo Chan<tab/>Sample Ltd</p>
          <p id="_p9">After the list.</p>
        </clause></sections>
      </metanorma>
    XML
  end
  let(:page) do
    model = Metanorma::Ieee::Document::Root.from_xml(xml)
    Nokogiri::HTML(Metanorma::Html::Generator.generate(model))
  end
  let(:table) { page.at("table") }

  it "turns the member header paragraph into the table header row" do
    expect(table.css("thead tr th, thead tr td").map { |c| c.text.strip })
      .to eq(["Name", "Organization"])
  end

  it "turns each member paragraph into a body row split on the tab" do
    rows = table.css("tbody tr").map do |r|
      r.css("td").map { |c| c.text.strip }
    end
    expect(rows).to eq([["Ann Lee", "Example Corp"], ["Bo Chan", "Sample Ltd"]])
  end

  it "keeps the inline markup inside a cell" do
    expect(table.at("tbody tr td em").text).to eq("Corp")
  end

  it "does not print the member paragraphs a second time" do
    expect(page.css("p").map(&:text).join).not_to include("Ann Lee")
  end

  it "keeps the surrounding paragraphs in place" do
    expect(page.css("p").map { |p| p.text.strip })
      .to include("Before the list.", "After the list.")
  end
end
