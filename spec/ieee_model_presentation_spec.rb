# frozen_string_literal: true

# Self-contained: the IEEE presentation pipeline runs on Moxml/Leptris, with
# no Nokogiri dependency.
require "tmpdir"
require "fileutils"
require "metanorma"
require "metanorma-ieee"

RSpec.describe "Metanorma::Ieee model presentation" do
  HEADER = <<~ADOC
    = IEEE model test
    :docnumber: 100
    :edition: 1
    :revdate: 2026-01-01
    :copyright-year: 2026
    :docstage: published
    :language: en
    :doctype: standard
    :mn-document-class: ieee
    :mn-output-extensions: xml,presentation
    :local-cache-only:
  ADOC

  BODY = <<~ADOC

    == Scope

    This standard applies to <<ref1>>.

    [bibliography]
    == References

    * [[[ref1]]] _IEEE_ Standard, Test reference.
  ADOC

  def compile_model(adoc)
    Dir.mktmpdir("ieee-model-spec") do |dir|
      source = File.join(dir, "document.adoc")
      File.write(source, adoc)
      out = File.join(dir, "out")
      FileUtils.mkdir_p(out)
      compiler = Metanorma::Compile.new
      compiler.compile(source, type: :ieee,
                               extension_keys: %i[xml presentation],
                               output_dir: out, agree_to_terms: true,
                               install_fonts: false, novalid: true,
                               base_dir: dir, frontend: :model)
      expect(compiler.errors).to eq([])
      [File.read(File.join(out, "document.xml"), encoding: "UTF-8"),
       File.read(File.join(out, "document.presentation.xml"),
                 encoding: "UTF-8")]
    end
  end

  it "compiles a bibliography and its xrefs to presentation XML without Nokogiri" do
    _semantic, presentation = compile_model(HEADER + BODY)

    expect(presentation).to include('type="presentation"')
    expect(presentation).to include('<bibitem id="ref1"')
    expect(presentation).to include('fmt-xref target="ref1"')
  end

  it "strips the leading clause word from an xref label" do
    Dir.mktmpdir("ieee-model-spec") do |dir|
      converter = Metanorma::Ieee::Presentation::XMLConvert.new(
        language: "en", script: "Latn", workdir: dir,
      )

      expect(converter.strip_initial_clause(
               '<span class="fmt-element-name">Clause</span> 5.1',
             )).to eq("5.1")
    end
  end
end
