require "spec_helper"
require "metanorma-core"
require "zip"

RSpec.describe Metanorma::Ieee::Processor do
  registry = Metanorma::Registry.instance
  registry.register(Metanorma::Ieee::Processor)
  processor = registry.find_processor(:ieee)

  inputxml = <<~INPUT
      <metanorma xmlns="http://riboseinc.com/isoxml" flavor="ieee">
      <sections>
        <terms id="_" anchor="H" obligation="normative" displayorder="1"><fmt-title>Terms</fmt-title>
          <term id="_" anchor="J">
            <fmt-name>1.1.</fmt-name>
            <fmt-preferred><p>Term2</p></fmt-preferred>
          </term>
        </terms>
        <preface/>
      </sections>
    </metanorma>
  INPUT

  it "registers against metanorma" do
    expect(processor).not_to be nil
  end

  it "registers output formats against metanorma" do
    output = <<~OUTPUT
      [[:doc, "docx"], [:docx, "docx"], [:html, "html"], [:ieee, "ieee.xml"], [:pdf, "pdf"], [:presentation, "presentation.xml"], [:rxl, "rxl"], [:sts, "sts.xml"], [:xml, "xml"]]
    OUTPUT
    expect(processor.output_formats.sort.to_s).to eq output.strip
  end

  it "registers version against metanorma" do
    expect(processor.version.to_s).to match(%r{^Metanorma::Ieee })
  end

  it "generates IsoDoc XML from a blank document" do
    input = <<~INPUT
      #{ASCIIDOC_BLANK_HDR}
    INPUT
    output = <<~OUTPUT
        #{blank_hdr_gen}
        <sections/>
      </metanorma>
    OUTPUT
    expect(strip_guid(processor.input_to_isodoc(input, nil)))
      .to be_xml_equivalent_to output
  end

  it "generates IEEE XML from Metanorma XML" do
    FileUtils.rm_f "test.xml"
    FileUtils.rm_f "test.ieee.xml"
    File.write("test.xml", inputxml)
    processor.output(inputxml, "test.xml", "test.ieee.xml", :ieee)
    expect(File.exist?("test.ieee.xml")).to be true
    FileUtils.rm_f "test.ieee.xml"
    begin
      expect do
        processor.output(inputxml, "test.xml", "test.ieee.xml", :ieee,
                         { ieeedtd: "XXX" })
      end.to raise_error StandardError
    rescue StandardError
    end
  end

  it "writes a DOCX package for the .docx output" do
    xml = File.read("spec/fixtures/ieee/p987.6/document.presentation.xml")

    Dir.mktmpdir do |dir|
      out = File.join(dir, "test.docx")
      processor.output(nil, write_presentation(dir, xml), out, :docx)
      expect(File.binread(out, 2)).to eq("PK")
    end
  end

  it "writes a .docx package for the .doc output" do
    xml = File.read("spec/fixtures/ieee/p987.6/document.presentation.xml")

    Dir.mktmpdir do |dir|
      processor.output(nil, write_presentation(dir, xml),
                       File.join(dir, "test.doc"), :doc)
      expect(File.binread(File.join(dir, "test.docx"), 2)).to eq("PK")
      expect(File.exist?(File.join(dir, "test.doc"))).to be false
    end
  end

  it "renders both Word formats from presentation XML" do
    expect(processor.use_presentation_xml(:doc)).to be true
    expect(processor.use_presentation_xml(:docx)).to be true
    expect(processor.use_presentation_xml(:sts)).to be true
  end

  it "writes IEEE STS v2.0 XML for the :sts output" do
    xml = File.read("spec/fixtures/ieee/1127/compact.presentation.xml")

    Dir.mktmpdir do |dir|
      input = write_presentation(dir, xml)
      out = File.join(dir, "test.sts.xml")
      processor.output(nil, input, out, :sts)
      written = File.read(out)
      expect(written).to include('dtd-version="IEEE-2.0"')
      expect(written).to include("<std-meta>")
      expect(written).to include("<main>IEEE Guide for the Design")
    end
  end

  # :doc and :docx share the .docx name, and a compile asking for both
  # runs them on two threads.
  it "leaves a .docx that unpacks when :doc and :docx write it at once" do
    xml = File.read("spec/fixtures/ieee/p987.6/document.presentation.xml")

    Dir.mktmpdir do |dir|
      input = write_presentation(dir, xml)
      out = File.join(dir, "test.docx")
      %i[doc docx].map do |format|
        Thread.new { processor.output(nil, input, out, format) }
      end.each(&:join)
      Zip::File.open(out) do |zip|
        expect(zip.map { |e| e.get_input_stream.read.size }).to all(be >= 0)
        expect(zip.find_entry("word/document.xml")).not_to be_nil
      end
    end
  end

  def write_presentation(dir, xml)
    File.join(dir, "test.presentation.xml").tap { |f| File.write(f, xml) }
  end
end
