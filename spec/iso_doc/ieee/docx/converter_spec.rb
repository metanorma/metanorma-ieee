# frozen_string_literal: true

require "spec_helper"

RSpec.describe Metanorma::Ieee::Docx::Converter do
  let(:dir) { Dir.mktmpdir }
  let(:xml) do
    File.read("spec/fixtures/ieee/p987.6/document.presentation.xml")
  end

  after(:example) { FileUtils.remove_entry(dir) }

  def path(name)
    File.join(dir, name)
  end

  it "gives the legacy Word names a .docx name", :aggregate_failures do
    %w[a/test.doc test.DOC test.mhtml test.docx].each do |name|
      expect(described_class.docx_name(name))
        .to eq "#{name.sub(/\.\w+\z/, '')}.docx"
    end
  end

  context "when asked for a .doc file" do
    subject(:out) do
      described_class.new({})
        .convert("test.presentation.xml", xml, false, path("test.doc"))
    end

    it "writes a DOCX package named .docx", :aggregate_failures do
      expect(out).to eq path("test.docx")
      expect(File.binread(out, 2)).to eq("PK")
      expect(File).not_to exist(path("test.doc"))
    end
  end

  context "when no output is given" do
    before(:example) do
      File.write(path("test.presentation.xml"), xml)
      described_class.new({}).convert(path("test.presentation.xml"))
    end

    it "names the DOCX after the Presentation XML file" do
      expect(File.binread(path("test.docx"), 2)).to eq("PK")
    end
  end

  it "leaves no legacy Word converter behind", :aggregate_failures do
    expect(defined?(Metanorma::Ieee::Presentation::WordConvert)).to be_nil
    expect(defined?(Metanorma::Ieee::Presentation::WordWPConvert)).to be_nil
    expect(defined?(Html2Doc::Ieee)).to be_nil
    expect(Metanorma::Ieee::Presentation::XrefHost.superclass).to eq Metanorma::Presentation::Convert
  end
end
