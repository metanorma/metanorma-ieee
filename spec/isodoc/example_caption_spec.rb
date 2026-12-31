require "spec_helper"

RSpec.describe Metanorma::Ieee do
  it "puts each part of an example caption in italics" do
    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
        <preface><foreword>
          <example id="E1"><name>Title <strong>A</strong></name><p>Text</p></example>
        </foreword></preface>
      </iso-standard>
    INPUT
    xml = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options).convert("test", input, true)
    name = Nokogiri::XML(xml).at("//xmlns:example/xmlns:fmt-name")
    expect(name.children.map(&:name).uniq).to eq ["em"]
    expect(name.text).to include "Title A"
  end
end
