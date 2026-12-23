require "simplecov"
SimpleCov.start do
  add_filter "/spec/"
end

require "debug"
require "bundler/setup"
require "asciidoctor"
require "metanorma-ieee"
require "metanorma-standoc"
require "rspec/matchers"
require "canon/rspec_matchers"
require "isodoc/spec_helpers/canon_html_input_guard"
require "htmlentities"
require "metanorma-core"
require "metanorma/ieee"
require "canon"

Canon::Config.instance.profile = :metanorma

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  #   config.around do |example|
  #     Dir.mktmpdir("rspec-") do |dir|
  #       ["spec/assets/", "spec/examples/", "spec/fixtures/"].each do |assets|
  #         tmp_assets = File.join(dir, assets)
  #         FileUtils.mkdir_p tmp_assets
  #         FileUtils.cp_r Dir.glob("#{assets}*"), tmp_assets
  #       end
  #       Dir.chdir(dir) { example.run }
  #     end
  #   end
end

OPTIONS = [{ backend: :ieee, header_footer: true }].freeze

def presxml_options
  { semanticxmlinsert: "false" }
end

def metadata(xml)
  xml.sort.to_h.delete_if do |k, v|
    k.to_s == "bibdata" || v.nil? || (v.respond_to?(:empty?) && v.empty?)
  end
end

def htmlencode(xml)
  HTMLEntities.new.encode(xml, :hexadecimal)
    .gsub("&#x3e;", ">").gsub("&#xa;", "\n")
    .gsub("&#x22;", '"').gsub("&#x3c;", "<")
    .gsub("&#x26;", "&").gsub("&#x27;", "'")
    .gsub(/\\u(....)/) do |_s|
    "&#x#{$1.downcase};"
  end
end

def strip_guid(xml)
  xml.gsub(%r{ id=['"]_[^"']+['"]}, ' id="_"')
    .gsub(%r{ semx-id="[^"]+"}, "")
    .gsub(%r{ original-id=['"]_[^"']+['"]}, ' original-id="_"')
    .gsub(%r{ target=['"]_[^"']+['"]}, ' target="_"')
    .gsub(%r{ source=['"]_[^"']+['"]}, ' source="_"')
    .gsub(%r{ original-reference=['"][^"']{3,}+['"]}, ' original-reference="_"')
    .gsub(%r{ name=['"]_[^"']+['"]}, ' name="_"')
    .gsub(%r( href=['"]#_?[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{13}['"]), ' href="#_"')
    .gsub(%r( href=['"]#(fn:)_?[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12,13}['"]), ' href="#fn:_"')
    .gsub(%r( name=['"][0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{13}['"]), ' name="_"')
    .gsub(%r( name=['"]ftn_?[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12,13}['"]), ' name="ftn_"')
    .gsub(%r( id=['"][0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{13}['"]), ' id="_"')
    .gsub(%r( id=['"]ftn_?[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12,13}['"]), ' id="ftn_"')
    .gsub(%r( id=['"]fn:_?[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12,13}['"]), ' id="fn:_"')
    .gsub(%r[ src="([^/]+)/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.], ' src="\\1/_.')
    .gsub(%r[ src='([^/]+)/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.], " src='\\1/_.")
    .gsub(%r[ reference=['"][0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}.], ' reference="_"')
    .gsub(%r[ reference=['"]_([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}_+)+], ' reference="__')
    .gsub(%r[ bibitemid=['"]_[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}.], ' bibitemid="_"')
    .gsub(%r[ NOTEREF _Ref\d+], " NOTEREF _Ref")
    .gsub(%r[mso-bookmark:_Ref\d+], "mso-bookmark:_Ref")
    .gsub(%r{<fetched>[^<]+</fetched>}, "<fetched/>")
    .gsub(%r{ schema-version="[^"]+"}, "")
end

ASCIIDOC_BLANK_HDR = <<~HDR.freeze
  = Document title
  Author
  :docfile: test.adoc
  :nodoc:
  :novalid:

HDR

VALIDATING_BLANK_HDR = <<~HDR.freeze
  = Document title
  Author
  :docfile: test.adoc
  :nodoc:
  :no-isobib:

HDR

# The committed relaton cache is fixture data: compiles prune and
# reorder its entries, so every run reads a fresh copy under a temp
# directory and the tracked directory stays untouched.
require "fileutils"
require "tmpdir"

IEEE_RELATONDB_DIR = File.join(Dir.mktmpdir("ieee-relatondb"), "relatondb").freeze
IEEE_RELATONDB_SRC = File.expand_path("relatondb", __dir__).freeze
FileUtils.cp_r(IEEE_RELATONDB_SRC, IEEE_RELATONDB_DIR)

RSpec.configure do |config|
  # Every example starts from the committed cache: compiles prune and
  # reorder entries, so a shared copy would make each example's render
  # depend on its predecessors.
  config.around(:example) do |example|
    FileUtils.rm_rf(IEEE_RELATONDB_DIR)
    FileUtils.cp_r(IEEE_RELATONDB_SRC, IEEE_RELATONDB_DIR)
    example.run
  end
end

LOCAL_CACHED_ISOBIB_BLANK_HDR = <<~HDR.freeze
  = Document title
  Author
  :docfile: test.adoc
  :nodoc:
  :novalid:
  :local-cache-only: #{IEEE_RELATONDB_DIR}

HDR

def boilerplate_read(file, xmldoc)
  conv = Metanorma::Ieee::Converter.new(:ieee, {})
  conv.init(Asciidoctor::Document.new([]))
  cl = Metanorma::Ieee::Cleanup.new(conv)
  file.gsub!(/(?<!\{)(\{\{[^{}]+\}\})(?!\})/, "pass:[\\1]")
  isodoc = cl.boilerplate_isodoc(xmldoc)
  # conv.boilerplate_isodoc_values(isodoc)
  x = isodoc.populate_template(file, nil)
  ret = cl.boilerplate_file_restructure(x)
  cl.footnote_boilerplate_renumber(ret)
  ret.to_xml(encoding: "UTF-8", indent: 2,
             save_with: Nokogiri::XML::Node::SaveOptions::AS_XML)
    .gsub(/<(\/)?sections>/, "<\\1boilerplate>")
    .gsub(/ id="_[^"]+"/, " id='_'")
end

def boilerplate(xmldoc)
  file = File.join(File.dirname(__FILE__), "..", "lib", "metanorma", "ieee",
                   "boilerplate.adoc")
  ret = Nokogiri::XML(boilerplate_read(
                        File.read(file, encoding: "utf-8")
                        .gsub(/<\/?membership>/, ""), xmldoc
                      ))
  ret.at("//p[@type='emeritus_sign']")&.remove
  ret.at("//clause[@anchor='boilerplate_word_usage']")&.remove
  ret.xpath("//passthrough").each(&:remove)
  ret.xpath("//li").each { |x| x["id"] = "_" }
  strip_guid(ret.root.to_xml(encoding: "UTF-8", indent: 2,
                             save_with: Nokogiri::XML::Node::SaveOptions::AS_XML))
    .gsub("&amp;lt;", "&lt;")
    .gsub("&amp;gt;", "&gt;")
  # .gsub("&lt;Date Approved&gt;", "&lt;‌Date Approved&gt;‌")
end

def ieeedoc(lang)
  script = case lang
           when "zh" then "Hans"
           else
             "Latn"
           end
  <<~"INPUT"
             <metanorma xmlns="http://riboseinc.com/isoxml">
             <bibdata type="standard">
             <title language="en" type="main">An ITU Standard</title>
             <title language="fr" type="main">Un Standard ITU</title>
             <docidentifier type="IEEE">12345</docidentifier>
             <language>#{lang}</language>
             <script>#{script}</script>
             <keyword>A</keyword>
             <keyword>B</keyword>
             <ext>
             <doctype>recommendation</doctype>
             <flavor>ieee</flavor>
             </ext>
             </bibdata>
    <preface>
    <abstract><title>Abstract</title>
    <p>This is an abstract</p>
    </abstract>
    <clause id="A0"><title>History</title>
    <p>history</p>
    </clause>
    <foreword obligation="informative">
       <title>Foreword</title>
       <p id="A">This is a preamble</p>
     </foreword>
      <introduction id="B" obligation="informative"><title>Introduction</title><clause id="C" inline-header="false" obligation="informative">
       <title>Introduction Subsection</title>
     </clause>
     </introduction></preface><sections>
     <clause id="D" obligation="normative" type="scope">
       <title>Scope</title>
       <p id="E">Text</p>
     </clause>

     <terms id="I" obligation="normative">
       <term id="J">
       <preferred>Term2</preferred>
     </term>
     </terms>
     <definitions id="L">
       <dl>
       <dt>Symbol</dt>
       <dd>Definition</dd>
       </dl>
     </definitions>
     <clause id="M" inline-header="false" obligation="normative"><title>Clause 4</title><clause id="N" inline-header="false" obligation="normative">
       <title>Introduction</title>
     </clause>
     <clause id="O" inline-header="false" obligation="normative">
       <title>Clause 4.2</title>
     </clause></clause>

     </sections><annex id="P" inline-header="false" obligation="normative">
       <title>Annex</title>
       <clause id="Q" inline-header="false" obligation="normative">
       <title>Annex A.1</title>
       <clause id="Q1" inline-header="false" obligation="normative">
       <title>Annex A.1a</title>
       </clause>
     </clause>
     </annex><bibliography><references id="R" obligation="informative" normative="true">
       <title>References</title>
     </references><clause id="S" obligation="informative">
       <title>Bibliography</title>
       <references id="T" obligation="informative" normative="false">
       <title>Bibliography Subsection</title>
     </references>
     </clause>
     </bibliography>
     </metanorma>
  INPUT
end

BLANK_HDR = <<~"HDR".freeze
  <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::Ieee::VERSION}" flavor="ieee">
         <bibdata type="standard">
         <title type="title-abbrev" language="en">IEEE Std. for Document title</title>
      <title type="main" language="en">IEEE Standard for Document title</title>
      <title language="en" type="title-main">Document title</title>
                  <contributor>
             <role type="author"/>
             <organization>
               <name>Institute of Electrical and Electronic Engineers</name>
               <abbreviation>IEEE</abbreviation>
             </organization>
           </contributor>
       <contributor><role type="publisher"/><organization>
       <name>Institute of Electrical and Electronic Engineers</name>
       <abbreviation>IEEE</abbreviation></organization></contributor>
    <language>en</language>
    <script>Latn</script>
   <status>
           <stage>approved</stage>
   </status>

    <copyright>
      <from>#{Time.new.year}</from>
      <owner>
        <organization>
        <name>Institute of Electrical and Electronic Engineers</name>
       <abbreviation>IEEE</abbreviation>
        </organization>
      </owner>
    </copyright>
    <ext>
           <doctype>standard</doctype>
           <subdoctype>document</subdoctype>
           <flavor>ieee</flavor>
           <stage>approved</stage>
   </ext>
  </bibdata>
                    <metanorma-extension>
      <semantic-metadata>
         <stage-published>true</stage-published>
      </semantic-metadata>
            <presentation-metadata>
            <toc-heading-levels>2</toc-heading-levels>
         <html-toc-heading-levels>2</html-toc-heading-levels>
         <doc-toc-heading-levels>2</doc-toc-heading-levels>
         <pdf-toc-heading-levels>2</pdf-toc-heading-levels>
            </presentation-metadata>
          </metanorma-extension>
HDR

def blank_hdr_gen
  <<~"HDR"
    #{BLANK_HDR}
    #{boilerplate(Nokogiri::XML("#{BLANK_HDR}</metanorma>"))}
  HDR
end

HTML_HDR = <<~HDR.freeze
  <body lang='en'>
  <div class="title-section">
    <p>&#160;</p>
  </div>
  <br/>
  <div class="prefatory-section">
    <p>&#160;</p>
  </div>
  <br/>
  <div class="main-section">
      <br/>
    <div id="_" class="TOC">
      <h1 class="IntroTitle">Contents</h1>
    </div>
HDR

def word2xml(filename)
  File.read(filename, encoding: "UTF-8")
    .sub(/^.*<html/m, "<html")
    .sub(/<\/html>.*$/m, "</html>")
    .gsub("</o:", "</").gsub("<o:", "<")
    .gsub("epub:type", "type")
end

def mock_pdf
  allow(Mn2pdf).to receive(:convert) do |url, output, _c, _d|
    FileUtils.cp(url.gsub('"', ""), output.gsub('"', ""))
  end
end

def diagnostics_text(file = "test.diagnostics.json")
  File.exist?(file) or return ""
  JSON.parse(File.read(file, encoding: "utf-8"))["diagnostics"].map do |d|
    ref = d["message_ref"].to_s.empty? ? "" : "(#{d['message_ref']}) "
    ["#{d['rule_id']} #{ref}#{d['message']}", d["context"]].compact.join("\n")
  end.join("\n")
end

# Helper module for in-memory error capture in validation tests
module ValidationTestHelpers
  # VALIDATING_BLANK_HDR with the given severity-1 codes reclassified to
  # warning (:validation-warning:), for examples that check only the
  # message text, not the build gate (which stops on error-policy
  # diagnostics).
  def validating_hdr_warning(*codes)
    VALIDATING_BLANK_HDR.sub(
      ":no-isobib:\n",
      ":no-isobib:\n:validation-warning: #{codes.join(', ')}\n"
    )
  end

  # Convert document and return errors without excessive file I/O
  def convert_and_capture_errors(input, options = OPTIONS)
    # Use a consistent error file location
    error_file = "test.diagnostics.json"
    FileUtils.rm_rf(error_file)

    # Perform conversion
    Asciidoctor.convert(input, *options)

    diagnostics_text(error_file)
  end

  # Memoized conversion helper - converts once and caches result
  # Useful for Phase 2 optimization with shared contexts
  def make_shared_convert(identifier, input, options = OPTIONS)
    @_shared_conversion_cache ||= {}

    @_shared_conversion_cache[identifier] ||= convert_and_capture_errors(input,
                                                                         options)
  end
end

RSpec.configure do |config|
  # Include ValidationTestHelpers for tests marked with type: :validation
  config.include ValidationTestHelpers, type: :validation

  # Clean up conversion cache between test runs
  config.before(:suite) do
    @_shared_conversion_cache = {}
  end
end
