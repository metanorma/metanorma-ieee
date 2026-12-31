# frozen_string_literal: true

require "spec_helper"
require "metanorma/ieee/docx/adapter"
require "nokogiri"
require "zip"

RSpec.describe Metanorma::Ieee::Docx::Adapter do
  # The parts of the DOCX converted from +xml+.
  def convert(xml)
    Dir.mktmpdir do |dir|
      out = File.join(dir, "out.docx")
      described_class.new.convert(xml, out)
      Zip::File.open(out) do |zip|
        parts = zip.glob("word/*.xml").to_h do |entry|
          [File.basename(entry.name, ".xml"),
           Nokogiri::XML(entry.get_input_stream(&:read))]
        end
        parts.merge("entries" => zip.map(&:name))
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

  def footnote(parts, id)
    parts["footnotes"].at_xpath("//w:footnote[@w:id='#{id}']")
  end

  # The footnote whose reference carries a mark of its own.
  def unnumbered_footnote(parts)
    reference = parts["document"]
      .at_xpath("//w:footnoteReference[@w:customMarkFollows='1']")
    footnote(parts, reference["w:id"])
  end

  def column_widths(parts)
    parts["document"].at_xpath("//w:tblGrid")
      .xpath("./w:gridCol/@w:w").map { |w| w.value.to_i }
  end

  # The position, kind and leader of the tab of the paragraph reading +text+.
  def tab_of(parts, style, text)
    row = paragraphs_of(parts, style).find { |p| p.text == text }
    tab = row.at_xpath("./w:pPr/w:tabs/w:tab")
    [tab["w:val"], tab["w:pos"], tab["w:leader"]]
  end

  def published(statement)
    titled(sample, statement)
      .sub("<stage-published>false", "<stage-published>true")
  end

  def paragraphs_of(parts, style)
    parts["document"].xpath("//w:p[w:pPr/w:pStyle/@w:val='#{style}']")
  end

  # The numbering instance of each paragraph of +style+.
  def instances(parts, style)
    paragraphs_of(parts, style).map do |p|
      p.at_xpath("./w:pPr/w:numPr/w:numId/@w:val")&.value
    end
  end

  def defined_instances(parts)
    parts["numbering"].xpath("//w:num/@w:numId").map(&:value)
  end

  def field(parts)
    parts["document"].xpath("//w:instrText").map(&:text).grep(/TOC/)
  end

  # The running lines of the legacy header.html and header_amd.html, for
  # the sample (draft 3 of P987.6, copyright 2020).
  let(:draft_header) do
    ["P987.6/D3, January 2021",
     "Draft Standard for Recommended Practice for Preparing an IEEE " \
     "Standards Draft"]
  end
  let(:copyright) { "Copyright © 2020 IEEE. All rights reserved." }
  let(:draft_footer) do
    ["{PAGE}1", copyright,
     "This is an unapproved IEEE Standards Draft, subject to change."]
  end
  let(:wp_art) do
    %w[wp_image001 wp_image003 wp_image008].map { |i| "word/media/#{i}.emf" }
  end

  # The lines of a header or footer part, fields as {CODE} and tabs as
  # spaces, blank lines left out.
  def running_lines(parts, name)
    parts[name].xpath("//w:p").map do |p|
      p.xpath(".//w:t | .//w:instrText | .//w:tab").map do |n|
        case n.name
        when "instrText" then "{#{n.text.strip}}"
        when "tab" then " "
        else n.text
        end
      end.join.strip
    end.reject(&:empty?)
  end

  # A standard of the given sections.
  def document(sections, preface: "", extension: "", trailer: "")
    <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="presentation" flavor="ieee">
        <bibdata type="standard">
          <title type="title-main" language="en">Testing</title>
          <status><stage>approved</stage></status>
          <ext><doctype>standard</doctype></ext>
        </bibdata>
        #{extension}
        <preface>#{preface}</preface>
        <sections>#{sections}</sections>
        #{trailer}
      </metanorma>
    XML
  end

  # Released metanorma-iso (3.5.74 and before) parses into the ISO root
  # model, without the root_class hook of metanorma-iso#2120; the IEEE
  # preface (acknowledgements) must not depend on it.
  context "when the ISO adapter reads only its own root model" do
    before(:example) do
      allow_any_instance_of(Metanorma::Iso::Docx::Adapter) # rubocop:disable RSpec/AnyInstance
        .to receive(:parse_xml).and_raise("ISO parse_xml used")
    end

    it "parses into the IEEE root, with its preface", :aggregate_failures do
      model = described_class.new.send(:parse_xml, sample)
      expect(model).to be_a(described_class::Root)
      expect(model.preface).to respond_to(:acknowledgements)
    end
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

    # header.html, header h1 and footer f3 of a draft.
    it "keeps the legacy draft header and footer lines" do
      expect(running_lines(parts, "header1")).to eq(draft_header)
      expect(running_lines(parts, "footer1")).to eq(draft_footer)
    end

    # Whether each section holds a footnote, and whether it restarts them.
    def section_footnotes
      parts["document"].xpath("//w:body/*")
        .slice_after { |b| b.at_xpath("descendant-or-self::w:sectPr") }
        .map do |blocks|
          [blocks.any? { |b| b.at_xpath(".//w:footnoteReference") },
           !blocks.last.at_xpath("descendant-or-self::w:numRestart").nil?]
        end
    end

    # Restarting the first of them changes nothing in Word, and LibreOffice
    # then numbers the footnotes 0.
    it "restarts footnotes in each later section holding one" do
      holding, others = section_footnotes.partition(&:first)
      expect(holding.map(&:last)).to eq([false] + ([true] * (holding.size - 1)))
      expect(others.map(&:last)).to all(be(false))
      expect(holding.size).to be > 1
    end

    # The styles taking the annex list, and those its levels name.
    def annex_links
      claims = parts["styles"].xpath("//w:style[.//w:numId/@w:val='14']")
      linked = parts["numbering"]
        .xpath("//w:abstractNum[@w:abstractNumId='13']//w:pStyle/@w:val")
      [claims.map { |style| style["w:styleId"] }, linked.map(&:value)]
    end

    it "numbers each annex level through the one style naming it" do
      claims, linked = annex_links
      expect(linked).to eq(claims)
      expect(linked.first).to eq("IEEEStdsAnnex")
    end

    # Windows refuses to delete a file that is still open.
    def keep_the_template_locked
      allow(FileUtils).to receive(:remove_entry)
        .and_wrap_original do |remove, path, force = false|
          raise Errno::EACCES, path if !force && path.include?("ieee-docx")

          remove.call(path, force)
        end
    end

    it "finishes when the temporary template cannot be deleted" do
      keep_the_template_locked
      expect(convert(sample)["document"]).not_to be_nil
    end

    it "repeats table headings" do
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

    def notices_title
      "Important Notices and Disclaimers Concerning IEEE Standards Documents"
    end

    it "styles the introduction note and the notices" do
      expect(texts(parts, "IEEEStdsIntroduction").first)
        .to start_with("This introduction is not part of")
      expect(texts(parts, "IEEEStdsLevel1frontmatter"))
        .to include(notices_title, "Participants")
    end

    it "sets the balloting members in three columns" do
      expect(texts(parts, "IEEEStdsNamesList")).to include("Participant1")
      expect(attributes(parts, "//w:cols/@w:num")).to include("3")
    end

    def numbers
      instances(parts, "IEEEStdsNumberedListLevel1") +
        instances(parts, "IEEEStdsMultipleNotes")
    end

    it "numbers ordered lists and series of notes through Word" do
      expect(numbers).not_to be_empty
      expect(numbers - defined_instances(parts)).to be_empty
      expect(texts(parts, "IEEEStdsMultipleNotes").grep(/NOTE/)).to be_empty
    end

    it "lets Word number body captions, and keeps annex labels" do
      expect(texts(parts, "IEEEStdsRegularTableCaption"))
        .to eq(["—Table formatting"])
      expect(texts(parts, "TableCaption").first)
        .to match(/\ATable [A-Z]\.1—/)
      expect(instances(parts, "TableCaption").uniq).to eq(["0"])
    end

    it "centres the row headers that ask for it, in the column style" do
      expect(texts(parts, "IEEEStdsTableColumnHead"))
        .to include("Column heading")
      header = paragraphs_of(parts, "IEEEStdsTableColumnHead").first
      expect(header.xpath(".//w:b")).not_to be_empty
    end

    it "sets the where list as tabbed lines" do
      where = paragraphs_of(parts, "IEEEStdsEquationVariableList")
      expect(where.first.text).to eq("where")
      expect(where[1].xpath("./w:r/w:tab")).not_to be_empty
    end

    it "narrows the term column of the glossary" do
      widths = column_widths(parts)
      expect(widths.first).to be < widths.last
    end

    def contents
      texts(parts, "TOC1") + texts(parts, "TOC2")
    end

    it "asks the contents field for two levels of headings" do
      expect(field(parts).first).to include(
        "IEEEStds Level 1 Header,1,IEEEStds Level 2 Header,2," \
        "IEEEStds Annex,1,IEEEStds Annex Heading 2,2",
      )
    end

    it "lists annex headings to the second level, and no preface" do
      expect(contents.grep(/\A[A-Z]\.1\./)).not_to be_empty
      expect(contents.grep(/Introduction|\A[A-Z]\.\d\.\d/)).to be_empty
    end

    it "prints the feedback statement as a footnote without a number" do
      note = unnumbered_footnote(parts)
      expect(note.xpath(".//w:footnoteRef")).to be_empty
      expect(note.text).to include("PDF:")
    end

    it "styles the lines of the feedback statement" do
      styles = unnumbered_footnote(parts)
        .xpath("./w:p/w:pPr/w:pStyle/@w:val").map(&:value)
      expect(styles).to include("IEEEStdsCRTextReg", "IEEEStdsCRTextItal")
    end

    it "prints availability notes as footnotes only" do
      expect(all_texts(parts).grep(/are available from/)).to be_empty
      expect(parts["footnotes"].text).to include("are available from")
    end

    it "parts two footnote references with a comma" do
      separators = parts["document"].xpath(
        "//w:r[w:rPr/w:vertAlign/@w:val='superscript'][w:t=', ']",
      )
      expect(separators).not_to be_empty
    end

    it "sets the officers' lines tight against one another" do
      officers = parts["styles"]
        .at_xpath("//w:style[@w:styleId='IEEEStdsNamesCtr']")
      expect(officers.xpath("./w:pPr/w:contextualSpacing")).not_to be_empty
    end

    it "keeps a space between bulleted items" do
      bullets = parts["styles"]
        .at_xpath("//w:style[@w:styleId='IEEEStdsUnorderedList']")
      expect(bullets.xpath("./w:pPr/w:contextualSpacing")).to be_empty
    end

    it "restarts line numbers on each page" do
      expect(attributes(parts, "//w:lnNumType/@w:restart").uniq)
        .to eq(["newPage"])
    end

    it "prints each defined term once" do
      expect(texts(parts, "IEEEStdsDefinitions").grep(/\Acode set/))
        .to eq(["code set: See: coded character set."])
      expect(all_texts(parts)).not_to include("code set")
    end
  end

  context "with the parts the sample lacks", :aggregate_failures do
    def parts
      shared(:extras) do
        document(extras_sections, preface: extras_preface,
                                  extension: extras_extension,
                                  trailer: extras_comment)
      end
    end

    def extras_extension
      "<metanorma-extension><presentation-metadata>" \
        "<toc type=\"table\"><title>List of tables</title></toc>" \
        "</presentation-metadata></metanorma-extension>"
    end

    def extras_preface
      <<~XML
        <clause type="toc" id="toc"><fmt-title>Contents</fmt-title></clause>
        <acknowledgements id="ack"><title>Thanks</title>
          <fmt-title>Thanks</fmt-title><p>Thanks to the group.</p>
        </acknowledgements>
      XML
    end

    def extras_sections
      <<~XML
        <clause id="s" type="scope"><title>Scope</title>
          <fmt-title>1.<tab/>Scope</fmt-title>
          <p id="p1">The scope <fmt-annotation-start target="b"/>of testing<fmt-annotation-end target="b"/>.</p>
          <admonition id="e" type="editorial"><fmt-name>EDITORIAL NOTE</fmt-name><p>Edit this.</p></admonition>
          <pagebreak orientation="landscape"/>
          <table id="t"><fmt-name><span class="fmt-caption-label"><span class="fmt-element-name">Table</span> <semx element="autonum">1</semx></span><span class="fmt-caption-delim">—</span><semx element="name">Sizes</semx></fmt-name>
            <tbody><tr><th align="left">Head<br/>Subhead</th><td align="center">1</td></tr></tbody>
          </table>
          <pagebreak orientation="portrait"/>
        </clause>
      XML
    end

    def extras_comment
      <<~XML
        <annotation-container>
          <annotation id="a" reviewer="Ada"><p>Check this.</p></annotation>
          <fmt-annotation-body id="b"><semx element="annotation" source="a"><p>Check this.</p></semx></fmt-annotation-body>
        </annotation-container>
      XML
    end

    it "prints the scope as the abstract of a standard without one" do
      expect(texts(parts, "IEEEStdsAbstractBody").first)
        .to start_with("Abstract: The scope of testing")
    end

    it "prints the acknowledgements" do
      expect(all_texts(parts)).to include("Thanks to the group.")
    end

    it "anchors a review comment to its text" do
      expect(parts["comments"].text).to include("Check this.")
      %w[commentRangeStart commentRangeEnd commentReference].each do |mark|
        expect(parts["document"].xpath("//w:#{mark}")).not_to be_empty
      end
      expect(parts["document"].text).not_to include("\u{E001}")
    end

    it "styles an editorial note as help text" do
      expect(texts(parts, "zzHelp")).to eq(["EDITORIAL NOTE", "Edit this."])
    end

    it "turns the pages a landscape break asks for" do
      expect(attributes(parts, "//w:pgSz/@w:orient")).to eq(["landscape"])
      expect(attributes(parts, "//w:pgSz/@w:w")).to include("15840")
    end

    it "splits a row header into its head and subhead" do
      expect(texts(parts, "IEEEStdsTableLineHead")).to eq(["Head"])
      expect(texts(parts, "IEEEStdsTableLineSubhead")).to eq(["Subhead"])
      expect(texts(parts, "IEEEStdsTableData-Center")).to eq(["1"])
    end

    it "adds the list of tables asked for" do
      expect(field(parts).last).to include("IEEEStds Regular Table Caption")
      expect(texts(parts, "TOC1")).to include("Table 1—Sizes1")
    end
  end

  context "with tables in and around other tables", :aggregate_failures do
    def parts
      shared(:tables) { document(nested_tables, preface: introduction) }
    end

    def nested_tables
      <<~XML
        <clause id="c"><title>Sizes</title><fmt-title>1.<tab/>Sizes</fmt-title>
          <table id="outer"><tbody><tr>
            <td align="center">#{inner_table}<p id="after">Tail</p></td>
            <th>Row head</th>
          </tr></tbody></table>
        </clause>
      XML
    end

    def inner_table
      "<table id=\"inner\"><thead><tr><th>Inner head</th></tr></thead>" \
        "<tbody><tr><td>x</td></tr></tbody></table>"
    end

    def introduction
      <<~XML
        <introduction id="i"><title>Introduction</title><fmt-title>Introduction</fmt-title>
          <table id="p" unnumbered="true"><tbody><tr><td>Plain cell</td></tr></tbody></table>
        </introduction>
      XML
    end

    def style_of(text)
      paragraphs(parts["document"]).find { |_, t| t == text }.first
    end

    def bold?(text)
      !parts["document"].at_xpath("//w:r[w:t='#{text}']/w:rPr/w:b").nil?
    end

    it "keeps the row header after a nested table" do
      expect(style_of("Row head")).to eq("IEEEStdsTableLineHead")
      expect(bold?("Row head")).to be(true)
    end

    it "keeps the outer cell's style after a nested table" do
      expect(style_of("Tail")).to eq("IEEEStdsTableData-Center")
      expect(style_of("Inner head")).to eq("IEEEStdsTableColumnHead")
    end

    it "keeps a table of the introduction as a table" do
      expect(parts["document"].xpath("//w:tbl//w:t[.='Plain cell']"))
        .not_to be_empty
    end
  end

  context "with a footer row and mixed cells in the ISBN table",
          :aggregate_failures do
    def parts
      shared(:isbn) do
        sample.sub(%r{(<table id="_isbn_pdf_print".*?)</tbody>}m,
                   "\\1#{mixed_row}</tbody><tfoot>#{foot_row}</tfoot>")
      end
    end

    def mixed_row
      "<tr><td>First</td><th>Second</th><td>Third</td></tr>"
    end

    def foot_row
      "<tr><td>Footer row</td></tr>"
    end

    def feedback_lines
      paragraphs(parts["footnotes"]).map(&:last)
    end

    it "prints the footer rows" do
      expect(feedback_lines).to include("Footer row")
    end

    it "keeps the cells in their order" do
      expect(feedback_lines).to include("FirstSecondThird")
    end
  end

  context "with an entity ballot", :aggregate_failures do
    def parts
      shared(:entity) do
        sample.sub(first_member, representatives)
          .sub(last_member, "\\0<p type=\"emeritus_sign\">*Emeritus</p>")
      end
    end

    # Whether the paragraph before the one reading +text+ breaks the section.
    def follows_break?(text)
      before = parts["document"]
        .at_xpath("//w:p[w:r/w:t='#{text}']/preceding-sibling::w:p[1]")
      !before.at_xpath("./w:pPr/w:sectPr").nil?
    end

    def last_member
      %r{<p type="officemember"[^>]*>SBMember9</p>}
    end

    # The first member paragraph of the sample.
    def first_member
      %r{<p type="officemember"[^>]*>Participant1</p>}
    end

    def representatives
      "<p type=\"officeorgrepmemberhdr\">Organization<tab/>Name</p>" \
        "<p type=\"officeorgrepmember\">Company<tab/>Person</p>" \
        "<p type=\"officemember\">Individual</p>"
    end

    # A page break there would leave a numbered line on the page before.
    it "starts the participants' page with a section break" do
      expect(follows_break?("Participants")).to be(true)
    end

    it "starts the columns before the first member after the rows" do
      expect(follows_break?("Individual")).to be(true)
    end

    it "sets no blank line before the member emeritus note" do
      expect(follows_break?("*Emeritus")).to be(true)
    end

    it "sets each representative at a tab with a leader to the name" do
      expect(tab_of(parts, "IEEEStdsNamesList", "CompanyPerson"))
        .to eq(%w[right 8640 dot])
    end
  end

  context "with an amendment", :aggregate_failures do
    def parts
      shared(:amendment) { amendment }
    end

    def amendment
      titled(sample, "Draft Amendment for Testing<br/>Amendment 2")
        .sub("<doctype>standard</doctype>", "<doctype>amendment</doctype>")
    end

    it "names it from its title statement" do
      expect(texts(parts, "IEEEStdsTitle").first)
        .to eq("P987.6™/D3Draft Amendment for TestingAmendment 2")
    end

    it "gives it contents" do
      expect(texts(parts, "IEEEStdsLevel1frontmatter")).to include("Contents")
    end

    # header_amd.html, header h1 and footer f3, which dates the copyright
    # by the draft (January 2021), not the document (2020).
    it "keeps the legacy amendment header and footer lines" do
      expect(running_lines(parts, "header1"))
        .to eq(["IEEE #{draft_header.first}"])
      expect(running_lines(parts, "footer1"))
        .to eq(draft_footer.map { |l| l.sub("© 2020", "© 2021") })
    end
  end

  context "with a published standard", :aggregate_failures do
    def parts
      shared(:published) { published("IEEE Standard for Testing") }
    end

    it "titles it without draft marks" do
      expect(texts(parts, "IEEEStdsTitle").first)
        .to eq("IEEE Standard for Testing")
    end

    it "runs no header over the cover, and numbers its lines" do
      cover = parts["document"].at_xpath("//w:sectPr")
      expect(cover.xpath("./w:headerReference")).to be_empty
      expect(cover.xpath("./w:lnNumType")).not_to be_empty
    end

    # header.html, header h1 and footer f3 of a published standard with no
    # draft number: no unapproved-draft line ({% if draft %}), and the cover
    # (mso-title-page) without either.
    def final
      shared(:final) do
        published("IEEE Standard for Testing")
          .gsub(%r{<version>.*?</version>}m, "")
      end
    end

    it "keeps the legacy published header and footer lines" do
      expect(running_lines(final, "header1").join("|"))
        .to match(/\AIEEE Std 987\.6-\d{4}\|IEEE /)
      expect(running_lines(final, "footer1")).to eq(["{PAGE}1", copyright])
      expect(final["document"].at_xpath("(//w:sectPr)[1]/w:footerReference"))
        .to be_nil
    end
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

    it "keeps it in a white paper with no preface" do
      without = convert(white_paper.sub(%r{<preface>.*</preface>}, ""))
      expect(all_texts(without)).to include("A short abstract.")
    end

    it "draws the title page and the back cover" do
      expect(parts["entries"]).to include("word/media/wp_image001.emf")
      expect(parts["document"].xpath("//w:pict//w:txbxContent").text)
        .to include("IEEE SA", "TABLE OF CONTENTS")
      expect(parts["footer1"].text).to include("IEEE SA")
      expect(parts["document"].text).not_to include("\u{E000}")
    end

    # header_wp.html: empty header h3; footer f3 with the page number,
    # "IEEE SA" and the copyright line; the logo artwork of the title page.
    it "keeps the legacy white paper running lines and logo artwork" do
      expect(running_lines(parts, "header1")).to be_empty
      expect(running_lines(parts, "footer1").join(" "))
        .to include("{PAGE}", "IEEE SA", "IEEE. All rights reserved.")
      expect(parts["entries"]).to include(*wp_art)
    end

    def pictures
      parts["document"].xpath("//w:pict/*[local-name()='shape']" \
                              "[*[local-name()='imagedata']]")
    end

    it "draws the images behind the text, without an outline" do
      expect(pictures.map { |p| p["style"] }).to all(include("z-index:-"))
      expect(pictures.map { |p| p["stroked"] }.uniq).to eq(["f"])
    end

    it "leaves the title page without a footer" do
      cover = parts["document"].at_xpath("//w:sectPr")
      expect(cover.xpath("./w:footerReference")).to be_empty
    end

    it "heads the authors of a document naming none" do
      expect(texts(parts, "AuthoredbyCover")).to include("Authored by")
    end

    it "breaks the sidebar title after the publisher" do
      lines = parts["document"].xpath("//w:txbxContent/w:p").map(&:text)
      expect(lines).to include("IEEE SA", "WHITE PAPER")
    end

    it "uses the white paper styles, without line numbers" do
      expect(texts(parts, "IEEESectionHeader").join).to include("Background")
      expect(texts(parts, "Bulletedlist")).to eq(["one"])
      expect(parts["document"].xpath("//w:lnNumType")).to be_empty
    end
  end
end
