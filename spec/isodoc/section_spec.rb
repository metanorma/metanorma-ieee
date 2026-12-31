require "spec_helper"

RSpec.describe Metanorma::Ieee do
  it "processes section names" do
    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
        <preface>
          <abstract obligation="informative">
            <title>Foreword</title>
            <p id="A">This is a preamble</p>
          </abstract>
          <introduction id="B" obligation="informative">
            <title>Introduction</title>
            <clause id="C" inline-header="false" obligation="informative">
              <title>Introduction Subsection</title>
            </clause>
            <p>This is patent boilerplate</p>
          </introduction>
          <acknowledgements obligation="informative">
            <title>Acknolwedgements</title>
            <p id="A">This is a preamble</p>
          </acknowledgements>
        </preface>
        <sections>
          <clause id="D" obligation="normative" type="overview">
            <title>Overview</title>
            <p id="E">Text</p>
            <clause id="D1" obligation="normative" type="scope">
            <title>Scope</title>
            </clause>
            <clause id="D2" obligation="normative" type="purpose">
            <title>Purpose</title>
            </clause>
          </clause>
          <clause id="H" obligation="normative">
            <title>Terms, Definitions, Symbols and Abbreviated Terms</title>
            <terms id="I" obligation="normative">
              <title>Normal Terms</title>
              <term id="J">
                <preferred><expression><name>Term2</name></expression></preferred>
              </term>
            </terms>
            <definitions id="K">
              <dl>
                <dt>Symbol</dt>
                <dd>Definition</dd>
              </dl>
            </definitions>
          </clause>
          <definitions id="L">
            <dl>
              <dt>Symbol</dt>
              <dd>Definition</dd>
            </dl>
          </definitions>
          <clause id="M" inline-header="false" obligation="normative">
            <title>Clause 4</title>
            <clause id="N" inline-header="false" obligation="normative">
              <title>Introduction</title>
            </clause>
            <clause id="O" inline-header="false" obligation="normative">
              <title>Clause 4.2</title>
            </clause>
          </clause>
        </sections>
        <annex id="P" inline-header="false" obligation="normative">
          <title>Annex</title>
          <clause id="Q" inline-header="false" obligation="normative">
            <title>Annex A.1</title>
            <clause id="Q1" inline-header="false" obligation="normative">
              <title>Annex A.1a</title>
            </clause>
          </clause>
          <references id="Q3" normative="false">
            <title>Annex Bibliography</title>
          </references>
        </annex>
        <bibliography>
          <references id="R" normative="true" obligation="informative">
            <title>Normative References</title>
          </references>
          <clause id="S" obligation="informative">
            <title>Bibliography</title>
            <references id="T" normative="false" obligation="informative">
              <title>Bibliography Subsection</title>
            </references>
          </clause>
        </bibliography>
      </iso-standard>
    INPUT

    presxml = <<~OUTPUT
       <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
          <preface>
             <clause type="toc" id="_" displayorder="1">
                <fmt-title depth="1" id="_">Contents</fmt-title>
             </clause>
             <abstract obligation="informative" id="_" displayorder="2">
                <title id="_">Foreword</title>
                <fmt-title depth="1" id="_">
                   <semx element="title" source="_">Foreword</semx>
                </fmt-title>
                <p id="A">This is a preamble</p>
             </abstract>
             <introduction id="B" obligation="informative" displayorder="3">
                <title id="_">Introduction</title>
                <fmt-title depth="1" id="_">
                   <semx element="title" source="_">Introduction</semx>
                </fmt-title>
                <clause id="C" inline-header="false" obligation="informative">
                   <title id="_">Introduction Subsection</title>
                   <fmt-title depth="2" id="_">
                      <semx element="title" source="_">Introduction Subsection</semx>
                   </fmt-title>
                </clause>
                <p>This is patent boilerplate</p>
             </introduction>
             <acknowledgements obligation="informative" id="_" displayorder="4">
                <title id="_">Acknolwedgements</title>
                <fmt-title depth="1" id="_">
                   <semx element="title" source="_">Acknolwedgements</semx>
                </fmt-title>
                <p id="A">This is a preamble</p>
             </acknowledgements>
          </preface>
          <sections>
             <clause id="D" obligation="normative" type="overview" displayorder="5">
                <title id="_">Overview</title>
                <fmt-title depth="1" id="_">
                   <span class="fmt-caption-label">
                      <semx element="autonum" source="D">1</semx>
                      <span class="fmt-clause-delim">.</span>
                   </span>
                   <span class="fmt-caption-delim">
                      <tab/>
                   </span>
                   <semx element="title" source="_">Overview</semx>
                </fmt-title>
                <fmt-xref-label>
                   <span class="fmt-element-name">Clause</span>
                   <semx element="autonum" source="D">1</semx>
                </fmt-xref-label>
                <p id="E">Text</p>
                <clause id="D1" obligation="normative" type="scope">
                   <title id="_">Scope</title>
                   <fmt-title depth="2" id="_">
                      <span class="fmt-caption-label">
                         <semx element="autonum" source="D">1</semx>
                         <span class="fmt-autonum-delim">.</span>
                         <semx element="autonum" source="D1">1</semx>
                         <span class="fmt-clause-delim">.</span>
                      </span>
                      <span class="fmt-caption-delim">
                         <tab/>
                      </span>
                      <semx element="title" source="_">Scope</semx>
                   </fmt-title>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Clause</span>
                      <semx element="autonum" source="D">1</semx>
                      <span class="fmt-autonum-delim">.</span>
                      <semx element="autonum" source="D1">1</semx>
                   </fmt-xref-label>
                </clause>
                <clause id="D2" obligation="normative" type="purpose">
                   <title id="_">Purpose</title>
                   <fmt-title depth="2" id="_">
                      <span class="fmt-caption-label">
                         <semx element="autonum" source="D">1</semx>
                         <span class="fmt-autonum-delim">.</span>
                         <semx element="autonum" source="D2">2</semx>
                         <span class="fmt-clause-delim">.</span>
                      </span>
                      <span class="fmt-caption-delim">
                         <tab/>
                      </span>
                      <semx element="title" source="_">Purpose</semx>
                   </fmt-title>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Clause</span>
                      <semx element="autonum" source="D">1</semx>
                      <span class="fmt-autonum-delim">.</span>
                      <semx element="autonum" source="D2">2</semx>
                   </fmt-xref-label>
                </clause>
             </clause>
             <clause id="H" obligation="normative" displayorder="7">
                <title id="_">Terms, Definitions, Symbols and Abbreviated Terms</title>
                <fmt-title depth="1" id="_">
                   <span class="fmt-caption-label">
                      <semx element="autonum" source="H">3</semx>
                      <span class="fmt-clause-delim">.</span>
                   </span>
                   <span class="fmt-caption-delim">
                      <tab/>
                   </span>
                   <semx element="title" source="_">Terms, Definitions, Symbols and Abbreviated Terms</semx>
                </fmt-title>
                <fmt-xref-label>
                   <span class="fmt-element-name">Clause</span>
                   <semx element="autonum" source="H">3</semx>
                </fmt-xref-label>
                <terms id="I" obligation="normative">
                   <title id="_">Normal Terms</title>
                   <fmt-title depth="2" id="_">
                      <span class="fmt-caption-label">
                         <semx element="autonum" source="H">3</semx>
                         <span class="fmt-autonum-delim">.</span>
                         <semx element="autonum" source="I">1</semx>
                         <span class="fmt-clause-delim">.</span>
                      </span>
                      <span class="fmt-caption-delim">
                         <tab/>
                      </span>
                      <semx element="title" source="_">Normal Terms</semx>
                   </fmt-title>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Clause</span>
                      <semx element="autonum" source="H">3</semx>
                      <span class="fmt-autonum-delim">.</span>
                      <semx element="autonum" source="I">1</semx>
                   </fmt-xref-label>
                   <term id="J">
                      <preferred id="_">
                         <expression>
                            <name id="_">Term2</name>
                         </expression>
                      </preferred>
                      <fmt-definition id="_">
                         <p>
                            <semx element="preferred" source="_">
                               <strong>
                                  <semx element="expression/name" source="_">Term2</semx>
                               </strong>
                            </semx>
                            :
                         </p>
                      </fmt-definition>
                   </term>
                </terms>
                <definitions id="K">
                   <title id="_">Acronyms and abbreviations</title>
                   <fmt-title depth="2" id="_">
                      <span class="fmt-caption-label">
                         <semx element="autonum" source="H">3</semx>
                         <span class="fmt-autonum-delim">.</span>
                         <semx element="autonum" source="K">2</semx>
                         <span class="fmt-clause-delim">.</span>
                      </span>
                      <span class="fmt-caption-delim">
                         <tab/>
                      </span>
                      <semx element="title" source="_">Acronyms and abbreviations</semx>
                   </fmt-title>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Clause</span>
                      <semx element="autonum" source="H">3</semx>
                      <span class="fmt-autonum-delim">.</span>
                      <semx element="autonum" source="K">2</semx>
                   </fmt-xref-label>
                   <dl>
                      <dt>Symbol</dt>
                      <dd>Definition</dd>
                   </dl>
                </definitions>
             </clause>
             <definitions id="L" displayorder="8">
                <title id="_">Acronyms and abbreviations</title>
                <fmt-title depth="1" id="_">
                   <span class="fmt-caption-label">
                      <semx element="autonum" source="L">4</semx>
                      <span class="fmt-clause-delim">.</span>
                   </span>
                   <span class="fmt-caption-delim">
                      <tab/>
                   </span>
                   <semx element="title" source="_">Acronyms and abbreviations</semx>
                </fmt-title>
                <fmt-xref-label>
                   <span class="fmt-element-name">Clause</span>
                   <semx element="autonum" source="L">4</semx>
                </fmt-xref-label>
                <dl>
                   <dt>Symbol</dt>
                   <dd>Definition</dd>
                </dl>
             </definitions>
             <clause id="M" inline-header="false" obligation="normative" displayorder="9">
                <title id="_">Clause 4</title>
                <fmt-title depth="1" id="_">
                   <span class="fmt-caption-label">
                      <semx element="autonum" source="M">5</semx>
                      <span class="fmt-clause-delim">.</span>
                   </span>
                   <span class="fmt-caption-delim">
                      <tab/>
                   </span>
                   <semx element="title" source="_">Clause 4</semx>
                </fmt-title>
                <fmt-xref-label>
                   <span class="fmt-element-name">Clause</span>
                   <semx element="autonum" source="M">5</semx>
                </fmt-xref-label>
                <clause id="N" inline-header="false" obligation="normative">
                   <title id="_">Introduction</title>
                   <fmt-title depth="2" id="_">
                      <span class="fmt-caption-label">
                         <semx element="autonum" source="M">5</semx>
                         <span class="fmt-autonum-delim">.</span>
                         <semx element="autonum" source="N">1</semx>
                         <span class="fmt-clause-delim">.</span>
                      </span>
                      <span class="fmt-caption-delim">
                         <tab/>
                      </span>
                      <semx element="title" source="_">Introduction</semx>
                   </fmt-title>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Clause</span>
                      <semx element="autonum" source="M">5</semx>
                      <span class="fmt-autonum-delim">.</span>
                      <semx element="autonum" source="N">1</semx>
                   </fmt-xref-label>
                </clause>
                <clause id="O" inline-header="false" obligation="normative">
                   <title id="_">Clause 4.2</title>
                   <fmt-title depth="2" id="_">
                      <span class="fmt-caption-label">
                         <semx element="autonum" source="M">5</semx>
                         <span class="fmt-autonum-delim">.</span>
                         <semx element="autonum" source="O">2</semx>
                         <span class="fmt-clause-delim">.</span>
                      </span>
                      <span class="fmt-caption-delim">
                         <tab/>
                      </span>
                      <semx element="title" source="_">Clause 4.2</semx>
                   </fmt-title>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Clause</span>
                      <semx element="autonum" source="M">5</semx>
                      <span class="fmt-autonum-delim">.</span>
                      <semx element="autonum" source="O">2</semx>
                   </fmt-xref-label>
                </clause>
             </clause>
             <references id="R" normative="true" obligation="informative" displayorder="6">
                <title id="_">Normative References</title>
                <fmt-title depth="1" id="_">
                   <span class="fmt-caption-label">
                      <semx element="autonum" source="R">2</semx>
                      <span class="fmt-clause-delim">.</span>
                   </span>
                   <span class="fmt-caption-delim">
                      <tab/>
                   </span>
                   <semx element="title" source="_">Normative References</semx>
                </fmt-title>
                <fmt-xref-label>
                   <span class="fmt-element-name">Clause</span>
                   <semx element="autonum" source="R">2</semx>
                </fmt-xref-label>
             </references>
          </sections>
          <annex id="P" inline-header="false" obligation="normative" autonum="A" displayorder="10">
             <title id="_">Annex</title>
             <fmt-title id="_">
                <strong>
                   <span class="fmt-caption-label">
                      <span class="fmt-element-name">Annex</span>
                      <semx element="autonum" source="P">A</semx>
                   </span>
                </strong>
                <br/>
                <span class="fmt-obligation">(normative)</span>
                <span class="fmt-caption-delim">
                   <br/>
                </span>
                <semx element="title" source="_">
                   <strong>Annex</strong>
                </semx>
             </fmt-title>
             <fmt-xref-label>
                <span class="fmt-element-name">Annex</span>
                <semx element="autonum" source="P">A</semx>
             </fmt-xref-label>
      <variant-title type="toc">
         <span class="fmt-caption-label">
            <span class="fmt-element-name">Annex</span>
            <semx element="autonum" source="P">A</semx>
         </span>
         <span class="fmt-caption-delim">
            <tab/>
         </span>
         <semx element="title" source="_">Annex</semx>
      </variant-title>
             <clause id="Q" inline-header="false" obligation="normative" autonum="A.1">
                <title id="_">Annex A.1</title>
                <fmt-title depth="2" id="_">
                   <span class="fmt-caption-label">
                      <semx element="autonum" source="P">A</semx>
                      <span class="fmt-autonum-delim">.</span>
                      <semx element="autonum" source="Q">1</semx>
                      <span class="fmt-clause-delim">.</span>
                   </span>
                   <span class="fmt-caption-delim">
                      <tab/>
                   </span>
                   <semx element="title" source="_">Annex A.1</semx>
                </fmt-title>
                <fmt-xref-label>
                   <span class="fmt-element-name">Annex</span>
                   <semx element="autonum" source="P">A</semx>
                   <span class="fmt-autonum-delim">.</span>
                   <semx element="autonum" source="Q">1</semx>
                </fmt-xref-label>
                <clause id="Q1" inline-header="false" obligation="normative" autonum="A.1.1">
                   <title id="_">Annex A.1a</title>
                   <fmt-title depth="3" id="_">
                      <span class="fmt-caption-label">
                         <semx element="autonum" source="P">A</semx>
                         <span class="fmt-autonum-delim">.</span>
                         <semx element="autonum" source="Q">1</semx>
                         <span class="fmt-autonum-delim">.</span>
                         <semx element="autonum" source="Q1">1</semx>
                         <span class="fmt-clause-delim">.</span>
                      </span>
                      <span class="fmt-caption-delim">
                         <tab/>
                      </span>
                      <semx element="title" source="_">Annex A.1a</semx>
                   </fmt-title>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Annex</span>
                      <semx element="autonum" source="P">A</semx>
                      <span class="fmt-autonum-delim">.</span>
                      <semx element="autonum" source="Q">1</semx>
                      <span class="fmt-autonum-delim">.</span>
                      <semx element="autonum" source="Q1">1</semx>
                   </fmt-xref-label>
                </clause>
             </clause>
             <references id="Q3" normative="false" autonum="A.2">
                <title id="_">Annex Bibliography</title>
                <fmt-title depth="2" id="_">
                   <span class="fmt-caption-label">
                      <semx element="autonum" source="P">A</semx>
                      <span class="fmt-autonum-delim">.</span>
                      <semx element="autonum" source="Q3">2</semx>
                      <span class="fmt-clause-delim">.</span>
                   </span>
                   <span class="fmt-caption-delim">
                      <tab/>
                   </span>
                   <semx element="title" source="_">Annex Bibliography</semx>
                </fmt-title>
                <fmt-xref-label>
                   <span class="fmt-element-name">Annex</span>
                   <semx element="autonum" source="P">A</semx>
                   <span class="fmt-autonum-delim">.</span>
                   <semx element="autonum" source="Q3">2</semx>
                </fmt-xref-label>
             </references>
          </annex>
          <bibliography>
             <clause id="S" obligation="informative" displayorder="11">
                <title id="_">Bibliography</title>
                <fmt-title depth="1" id="_">
                   <semx element="title" source="_">Bibliography</semx>
                </fmt-title>
                <references id="T" normative="false" obligation="informative">
                   <title id="_">Bibliography Subsection</title>
                   <fmt-title depth="2" id="_">
                      <semx element="title" source="_">Bibliography Subsection</semx>
                   </fmt-title>
                </references>
             </clause>
          </bibliography>
       </iso-standard>
    OUTPUT

    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input, true)
    expect(strip_guid(pres_output))
      .to be_xml_equivalent_to presxml
  end

  it "processes middle title" do
    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
        <bibdata>
          <title format="text/plain" type="main" language="en">Draft Recommended Practice for Title</title>
          <version>2</version>
          <ext>
            <doctype>Recommended Practice</doctype>
            <structuredidentifier>
              <project-number origyr="2016-05-01" part="1">17301</project-number>
            </structuredidentifier>
          </ext>
        </bibdata>
        <preface>
           <clause type="toc" id="_" displayorder="1"> <title depth="1">Contents</title> </clause> 
        </preface>
        <sections>
        <clause/>
        </sections>
      </iso-standard>
    INPUT
    presxml = <<~PRESXML
      <sections>
          <p class="zzSTDTitle1" displayorder="2">Draft Recommended Practice for Title</p>
          <clause id="_" displayorder="3">
             <fmt-title id="_" depth="1">
                <span class="fmt-caption-label">
                   <semx element="autonum" source="_">1</semx>
                   <span class="fmt-clause-delim">.</span>
                </span>
             </fmt-title>
             <fmt-xref-label>
                <span class="fmt-element-name">Clause</span>
                <semx element="autonum" source="_">1</semx>
             </fmt-xref-label>
          </clause>
       </sections>
    PRESXML
    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input, true)
    expect(strip_guid(Nokogiri::XML(pres_output)
                .at("//xmlns:sections").to_xml))
      .to be_xml_equivalent_to presxml
  end

  it "processes bibliography annex" do
    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
           <annex id='a' inline-header='false' obligation='normative'>
           <title>Appendix C</title>
           <references id='_' normative='false' obligation='informative'>
             <title>Bibliography</title>
             <p id='_'>
               Bibliographical references are resources that provide additional or
               helpful material but do not need to be understood or used to implement
               this standard. Reference to these resources is made for informational
               use only.
             </p>
             <bibitem id='ABC'>
               <formattedref format='application/x-isodoc+xml'/>
               <docidentifier>DEF</docidentifier>
             </bibitem>
           </references>
         </annex>
         </iso-standard>
    INPUT
    presxml = <<~OUTPUT
        <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
           <preface>
              <clause type="toc" id="_" displayorder="1">
                 <fmt-title id="_" depth="1">Contents</fmt-title>
              </clause>
           </preface>
           <annex id="a" inline-header="false" obligation="normative" autonum="A" displayorder="2">
              <title id="_">Appendix C</title>
              <fmt-title id="_">
                 <strong>
                    <span class="fmt-caption-label">
                       <span class="fmt-element-name">Annex</span>
                       <semx element="autonum" source="a">A</semx>
                    </span>
                 </strong>
                 <br/>
                 <span class="fmt-obligation">(normative)</span>
                 <span class="fmt-caption-delim">
                    <br/>
                 </span>
                 <semx element="title" source="_">
                    <strong>Appendix C</strong>
                 </semx>
              </fmt-title>
              <fmt-xref-label>
                 <span class="fmt-element-name">Annex</span>
                 <semx element="autonum" source="a">A</semx>
              </fmt-xref-label>
                    <variant-title type="toc">
         <span class="fmt-caption-label">
            <span class="fmt-element-name">Annex</span>
            <semx element="autonum" source="a">A</semx>
         </span>
         <span class="fmt-caption-delim">
            <tab/>
         </span>
         <semx element="title" source="_">Appendix C</semx>
      </variant-title>
              <references id="_" normative="false" obligation="informative">
                 <p id="_">
                 Bibliographical references are resources that provide additional or
                 helpful material but do not need to be understood or used to implement
                 this standard. Reference to these resources is made for informational
                 use only.
               </p>
                 <bibitem id="ABC">
                    <formattedref format="application/x-isodoc+xml"/>
                    <docidentifier type="metanorma-ordinal">[B1]</docidentifier>
                    <docidentifier>DEF</docidentifier>
                    <docidentifier scope="biblio-tag">DEF</docidentifier>
                    <biblio-tag>
                       [B1]
                       <tab/>
                       DEF,
                    </biblio-tag>
                 </bibitem>
              </references>
           </annex>
        </iso-standard>
    OUTPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input, true)
    expect(strip_guid(pres_output))
      .to be_xml_equivalent_to presxml
  end

  it "processes participants" do
    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
      <boilerplate>
              <legal-statement>
           <clause id="boilerplate-participants" type="participants" inline-header="false" obligation="normative">
         <title>Participants</title>
         <clause id="boilerplate-participants-wg" inline-header="false" obligation="normative">
           <p id="_">At the time this draft Standard was completed, the  had the following membership:</p>
           <ul id="_">
             <li>
               <dl id="_">
                 <dt>name</dt>
                 <dd>
                   <p id="_">
                     <span class="surname">Socrates</span>
                     <span class="forename">Adalbert</span>
                   </p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">Chair</p>
                 </dd>
               </dl>
             </li>
             <li>
               <dl id="_">
                 <dt>name</dt>
                 <dd>
                   <p id="_">Plato</p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">Technical editor</p>
                 </dd>
               </dl>
             </li>
             <li>
               <dl id="_">
                 <dt>name</dt>
                 <dd>
                   <p id="_">Aristotle</p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">Member</p>
                 </dd>
               </dl>
             </li>
             <li>
               <dl id="_">
                 <dt>name</dt>
                 <dd>
                   <p id="_">Anaximander</p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">member</p>
                 </dd>
               </dl>
             </li>
           </ul>
           <p id="_">This is an additional clause.</p>
         </clause>
         <clause id="boilerplate-participants-bg" inline-header="false" obligation="normative">
           <p id="_">The following members of the   Standards Association balloting group voted on this Standard. Balloters may have voted for approval, disapproval, or abstention.</p>
           <ul id="_">
             <li>
               <dl id="_">
                 <dt>name</dt>
                 <dd>
                   <p id="_">Athanasius of Alexandria</p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">member</p>
                 </dd>
               </dl>
             </li>
             <li>
               <dl id="_">
                 <dt>name</dt>
                 <dd>
                   <p id="_"><span class="forename">Basil</span> of <span class="surname">Caesarea</span></p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">member</p>
                 </dd>
               </dl>
             </li>
           </ul>
           <p id="_">And this is another list</p>
           <ul id="_">
             <li>
               <dl id="_">
                 <dt>company</dt>
                 <dd>
                   <p id="_">
                     <span class="organization">Microsoft</span>
                   </p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">member</p>
                 </dd>
               </dl>
             </li>
             <li>
               <dl id="_">
                 <dt>company</dt>
                 <dd>
                   <p id="_">
                     <span class="organization">Alphabet</span>
                   </p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">Member</p>
                 </dd>
               </dl>
             </li>
           </ul>
         </clause>
         <clause id="boilerplate-participants-sb" inline-header="false" obligation="normative">
           <p id="_">When the IEEE SA Standards Board approved this Standard on &lt;Date Approved&gt;, it had the following membership:</p>
           <ul id="_">
             <li>
               <dl id="_">
                 <dt>name</dt>
                 <dd>
                   <p id="_">Aeschylus</p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">Chair</p>
                 </dd>
               </dl>
             </li>
             <li>
               <dl id="_">
                 <dt>name</dt>
                 <dd>
                   <p id="_">Sophocles</p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">Technical editor</p>
                 </dd>
               </dl>
             </li>
             <li>
               <dl id="_">
                 <dt>name</dt>
                 <dd>
                   <p id="_">Euripides</p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">member</p>
                 </dd>
               </dl>
             </li>
             <li>
               <dl id="_">
                 <dt>name</dt>
                 <dd>
                   <p id="_">Aristophanes*</p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">member</p>
                 </dd>
               </dl>
             </li>
           </ul>
           <p id="_" type="emeritus_sign"><span class="cite_fn">*</span>Member Emeritus</p>
           <p id="_">This is an additional clause.</p>
           <ul id="_">
             <li>
               <dl id="_">
                 <dt>company</dt>
                 <dd>
                   <p id="_">
                     <span class="organization">Waldorf-Astoria</span>
                   </p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">member</p>
                 </dd>
               </dl>
             </li>
             <li>
               <dl id="_">
                 <dt>company</dt>
                 <dd>
                   <p id="_">
                     <span class="organization">Ritz</span>
                   </p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">Member</p>
                 </dd>
               </dl>
             </li>
           </ul>
           <p id="_">And again:</p>
           <ul id="_">
             <li>
               <dl id="_">
                 <dt>name</dt>
                 <dd>
                   <p id="_">name1</p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">member</p>
                 </dd>
               </dl>
             </li>
             <li>
               <dl id="_">
                 <dt>name</dt>
                 <dd>
                   <p id="_">name2</p>
                 </dd>
                 <dt>role</dt>
                 <dd>
                   <p id="_">member</p>
                 </dd>
               </dl>
             </li>
           </ul>
         </clause>
       </clause>
              </legal-statement>
      </boilerplate>
         </iso-standard>
    INPUT
    presxml = <<~OUTPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
         <boilerplate>
           <legal-statement>
             <clause id="boilerplate-participants" type="participants" inline-header="false" obligation="normative">
               <title id="_">Participants</title>
            <fmt-title id="_" depth="1">
                  <semx element="title" source="_">Participants</semx>
            </fmt-title>
               <clause id="boilerplate-participants-wg" inline-header="false" obligation="normative">
                 <p id="_">At the time this draft Standard was completed, the  had the following membership:</p>
                 <p type="officeholder" align="center"><strong><span class="surname">Socrates</span><span class="forename">Adalbert</span></strong>, <em><span class="au_role">Chair</span></em></p>
                 <p type="officeholder" align="center"><strong>Plato</strong>, <em><span class="au_role">Technical editor</span></em></p>
                 <p type="officemember">Aristotle</p>
                 <p type="officemember">Anaximander</p>
                 <p id="_">This is an additional clause.</p>
               </clause>
               <clause id="boilerplate-participants-bg" inline-header="false" obligation="normative">
                 <p id="_">The following members of the   Standards Association balloting group voted on this Standard. Balloters may have voted for approval, disapproval, or abstention.</p>
                 <p type="officemember">Athanasius of Alexandria</p>
                 <p type="officemember"><span class="forename">Basil</span> of <span class="surname">Caesarea</span></p>
                 <p id="_">And this is another list</p>
                 <p type="officeorgmember">
                   <span class="organization">Microsoft</span>
                 </p>
                 <p type="officeorgmember">
                   <span class="organization">Alphabet</span>
                 </p>
               </clause>
               <clause id="boilerplate-participants-sb" inline-header="false" obligation="normative">
                 <p id="_">When the IEEE SA Standards Board approved this Standard on &lt;Date Approved&gt;, it had the following membership:</p>
                 <p type="officeholder" align="center"><strong>Aeschylus</strong>, <em><span class="au_role">Chair</span></em></p>
                 <p type="officeholder" align="center"><strong>Sophocles</strong>, <em><span class="au_role">Technical editor</span></em></p>
                 <p type="officemember">Euripides</p>
                 <p type="officemember">Aristophanes<span class="cite_fn">*</span></p>
                 <p id="_" type="emeritus_sign"><span class="cite_fn">*</span>Member Emeritus</p>
                 <p id="_">This is an additional clause.</p>
                 <p type="officeorgmember">
                   <span class="organization">Waldorf-Astoria</span>
                 </p>
                 <p type="officeorgmember">
                   <span class="organization">Ritz</span>
                 </p>
                 <p id="_">And again:</p>
                 <p type="officemember">name1</p>
                 <p type="officemember">name2</p>
               </clause>
             </clause>
           </legal-statement>
         </boilerplate>
       </iso-standard>
    OUTPUT
    FileUtils.rm_rf "test.html"
    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input, true)
    expect(strip_guid(pres_output))
      .to be_xml_equivalent_to presxml
  end

  it "process clause" do
    input = <<~INPUT
          <iso-standard xmlns='http://riboseinc.com/isoxml' type="presentation">
          <bibdata><ext><doctype>standard</doctype></ext></bibdata>
          <sections>
        <clause id="A"><title>This is the clause title</title>
        <p>body</p>
        <clause id="B"><title>This is a subclause</title>
        <p>body</p>
        </clause>
        </clause>
        </sections>
      </iso-standard>
    INPUT
    presxml = <<~OUTPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
         <bibdata>
            <ext>
               <doctype>standard</doctype>
            </ext>
         </bibdata>
         <preface>
            <clause type="toc" id="_" displayorder="1">
               <fmt-title id="_" depth="1">Contents</fmt-title>
            </clause>
         </preface>
         <sections>
            <clause id="A" displayorder="2">
               <title id="_">This is the clause title</title>
               <fmt-title id="_" depth="1">
                  <span class="fmt-caption-label">
                     <semx element="autonum" source="A">1</semx>
                     <span class="fmt-clause-delim">.</span>
                     </span>
                     <span class="fmt-caption-delim">
                        <tab/>
                     </span>
                     <semx element="title" source="_">This is the clause title</semx>
               </fmt-title>
               <fmt-xref-label>
                  <span class="fmt-element-name">Clause</span>
                  <semx element="autonum" source="A">1</semx>
               </fmt-xref-label>
               <p>body</p>
               <clause id="B">
                  <title id="_">This is a subclause</title>
                  <fmt-title id="_" depth="2">
                     <span class="fmt-caption-label">
                        <semx element="autonum" source="A">1</semx>
                        <span class="fmt-autonum-delim">.</span>
                        <semx element="autonum" source="B">1</semx>
                        <span class="fmt-clause-delim">.</span>
                        </span>
                        <span class="fmt-caption-delim">
                           <tab/>
                        </span>
                        <semx element="title" source="_">This is a subclause</semx>
                  </fmt-title>
                  <fmt-xref-label>
                     <span class="fmt-element-name">Clause</span>
                     <semx element="autonum" source="A">1</semx>
                     <span class="fmt-autonum-delim">.</span>
                     <semx element="autonum" source="B">1</semx>
                  </fmt-xref-label>
                  <p>body</p>
               </clause>
            </clause>
         </sections>
      </iso-standard>
    OUTPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input, true)
    xml = Nokogiri::XML(pres_output)
    xml.at("//xmlns:localized-strings")&.remove
    expect(strip_guid(xml.to_xml))
      .to be_xml_equivalent_to presxml

    presxml = <<~OUTPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
          <bibdata>
             <ext>
                <doctype>whitepaper</doctype>
             </ext>
          </bibdata>
          <preface>
             <clause type="toc" id="_" displayorder="1">
                <fmt-title id="_" depth="1">Contents</fmt-title>
             </clause>
          </preface>
          <sections>
             <clause id="A" displayorder="2">
                <title id="_">This is the clause title</title>
                <fmt-title id="_" depth="1">
                   <span class="fmt-caption-label">
                      <semx element="autonum" source="A">1</semx>
                      <span class="fmt-clause-delim">.</span>
                      </span>
                      <span class="fmt-caption-delim">
                         <tab/>
                      </span>
                      <semx element="title" source="_">This is the clause title</semx>
                </fmt-title>
                <fmt-xref-label>
                   <span class="fmt-element-name">Clause</span>
                   <semx element="autonum" source="A">1</semx>
                </fmt-xref-label>
                <p>body</p>
                <clause id="B">
                   <title id="_">This is a subclause</title>
                   <fmt-title id="_" depth="2">
                      <span class="fmt-caption-label">
                         <semx element="autonum" source="A">1</semx>
                         <span class="fmt-autonum-delim">.</span>
                         <semx element="autonum" source="B">1</semx>
                         <span class="fmt-clause-delim">.</span>
                         </span>
                         <span class="fmt-caption-delim">
                            <tab/>
                         </span>
                         <semx element="title" source="_">This is a subclause</semx>
                   </fmt-title>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Clause</span>
                      <semx element="autonum" source="A">1</semx>
                      <span class="fmt-autonum-delim">.</span>
                      <semx element="autonum" source="B">1</semx>
                   </fmt-xref-label>
                   <p>body</p>
                </clause>
             </clause>
          </sections>
       </iso-standard>
    OUTPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input.sub("<doctype>standard</doctype>",
                                 "<doctype>whitepaper</doctype>"), true)
    xml = Nokogiri::XML(pres_output)
    xml.at("//xmlns:localized-strings")&.remove
    expect(strip_guid(xml.to_xml))
      .to be_xml_equivalent_to presxml
  end

  it "process annex" do
    input = <<~INPUT
          <iso-standard xmlns='http://riboseinc.com/isoxml' type="presentation">
          <bibdata><ext><doctype>standard</doctype></ext></bibdata>
        <annex id="A"><title>This is the annex title</title>
        <p>body</p>
        <clause id="B"><title>This is a subclause</title>
        <p>body</p>
        </clause>
        </annex>
      </iso-standard>
    INPUT
    presxml = <<~OUTPUT
      <annex id="A" autonum="A" displayorder="2">
         <title id="_">This is the annex title</title>
         <fmt-title id="_">
            <strong>
               <span class="fmt-caption-label">
                  <span class="fmt-element-name">Annex</span>
                  <semx element="autonum" source="A">A</semx>
               </span>
            </strong>
            <br/>
            <span class="fmt-obligation">(informative)</span>
            <span class="fmt-caption-delim">
               <br/>
            </span>
            <semx element="title" source="_">
               <strong>This is the annex title</strong>
            </semx>
         </fmt-title>
         <fmt-xref-label>
            <span class="fmt-element-name">Annex</span>
            <semx element="autonum" source="A">A</semx>
         </fmt-xref-label>
         <variant-title type="toc">
            <span class="fmt-caption-label">
               <span class="fmt-element-name">Annex</span>
               <semx element="autonum" source="A">A</semx>
            </span>
            <span class="fmt-caption-delim">
               <tab/>
            </span>
            <semx element="title" source="_">This is the annex title</semx>
         </variant-title>
         <p>body</p>
         <clause id="B" autonum="A.1">
            <title id="_">This is a subclause</title>
            <fmt-title depth="2" id="_">
               <span class="fmt-caption-label">
                  <semx element="autonum" source="A">A</semx>
                  <span class="fmt-autonum-delim">.</span>
                  <semx element="autonum" source="B">1</semx>
                  <span class="fmt-clause-delim">.</span>
               </span>
               <span class="fmt-caption-delim">
                  <tab/>
               </span>
               <semx element="title" source="_">This is a subclause</semx>
            </fmt-title>
            <fmt-xref-label>
               <span class="fmt-element-name">Annex</span>
               <semx element="autonum" source="A">A</semx>
               <span class="fmt-autonum-delim">.</span>
               <semx element="autonum" source="B">1</semx>
            </fmt-xref-label>
            <p>body</p>
         </clause>
      </annex>
    OUTPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input, true)
    expect(strip_guid(Nokogiri::XML(pres_output)
      .at("//xmlns:annex").to_xml))
      .to be_xml_equivalent_to presxml

    presxml = <<~OUTPUT
      <annex id="A" autonum="A" displayorder="2">
         <title id="_">This is the annex title</title>
         <fmt-title id="_">
            <span class="fmt-caption-label">
               <span class="fmt-element-name">Annex</span>
               <semx element="autonum" source="A">A</semx>
            </span>
            <span class="fmt-caption-delim">
               <br/>
            </span>
            <semx element="title" source="_">
               This is the annex title
            </semx>
         </fmt-title>
         <fmt-xref-label>
            <span class="fmt-element-name">Annex</span>
            <semx element="autonum" source="A">A</semx>
         </fmt-xref-label>
         <variant-title type="toc">
            <span class="fmt-caption-label">
               <span class="fmt-element-name">Annex</span>
               <semx element="autonum" source="A">A</semx>
            </span>
            <span class="fmt-caption-delim">
               <tab/>
            </span>
            <semx element="title" source="_">This is the annex title</semx>
         </variant-title>
         <variant-title type="sub">This is the annex title</variant-title>
         <p>body</p>
         <clause id="B" autonum="A.1">
            <title id="_">This is a subclause</title>
            <fmt-title depth="2" id="_">
               <span class="fmt-caption-label">
                  <semx element="autonum" source="A">A</semx>
                  <span class="fmt-autonum-delim">.</span>
                  <semx element="autonum" source="B">1</semx>
                  <span class="fmt-clause-delim">.</span>
               </span>
               <span class="fmt-caption-delim">
                  <tab/>
               </span>
               <semx element="title" source="_">This is a subclause</semx>
            </fmt-title>
            <fmt-xref-label>
               <span class="fmt-element-name">Annex</span>
               <semx element="autonum" source="A">A</semx>
               <span class="fmt-autonum-delim">.</span>
               <semx element="autonum" source="B">1</semx>
            </fmt-xref-label>
            <p>body</p>
         </clause>
      </annex>
    OUTPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input.sub("<doctype>standard</doctype>",
                                 "<doctype>whitepaper</doctype>"), true)
    expect(strip_guid(Nokogiri::XML(pres_output)
      .at("//xmlns:annex").to_xml))
      .to be_xml_equivalent_to presxml
  end
end
