require "spec_helper"

RSpec.describe Metanorma::Presentation do
  it "processes tables" do
    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
          <preface><foreword id="A">
          <table id="tableD-1" alt="tool tip" summary="long desc">
          <name>Hello</name>
        <thead>
          <tr>
            <td rowspan="2" align="left">Description</td>
            <td colspan="4" align="center">Rice sample</td>
          </tr>
          <tr>
            <td align="left">Arborio</td>
            <td align="center">Drago<fn reference="a">
        <p id="_0fe65e9a-5531-408e-8295-eeff35f41a55">Parboiled rice.</p>
      </fn></td>
            <td align="center">Balilla<fn reference="a">
        <p id="_0fe65e9a-5531-408e-8295-eeff35f41a55">Parboiled rice.</p>
      </fn></td>
            <td align="center">Thaibonnet</td>
          </tr>
          </thead>
          <tbody>
          <tr>
            <th align="left"><p>Number of laboratories retained after eliminating outliers<br/>
            Laboratory count</p></th>
            <td align="center">13</td>
            <td align="center">11</td>
            <td align="center">13</td>
            <td align="center">13</td>
          </tr>
          <tr>
            <td align="left">Mean value, g/100 g</td>
            <td align="center">81,2</td>
            <td align="center">82,0</td>
            <td align="center">81,8</td>
            <td align="center">77,7</td>
          </tr>
          </tbody>
          <tfoot>
          <tr>
            <td align="left">Reproducibility limit, <stem type="AsciiMath">R</stem> (= 2,83 <stem type="AsciiMath">s_R</stem>)</td>
            <td align="center">2,89</td>
            <td align="center">0,57</td>
            <td align="center">2,26</td>
            <td align="center">6,06</td>
          </tr>
        </tfoot>
        <key>
        <dl>
        <dt>Drago</dt>
      <dd>A type of rice</dd>
      </dl>
        </key>
      <note id="B"><p>This is a table about rice</p></note>
      </table>
          </foreword></preface>
          </iso-standard>
    INPUT

    presxml = <<~PRESXML
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
          <preface>
             <clause type="toc" id="_" displayorder="1">
                <fmt-title depth="1" id="_">Contents</fmt-title>
             </clause>
             <foreword id="A" displayorder="2">
                <title id="_">Foreword</title>
                <fmt-title depth="1" id="_">
                   <semx element="title" source="_">Foreword</semx>
                </fmt-title>
                <table id="tableD-1" alt="tool tip" summary="long desc" autonum="1">
                   <name id="_">Hello</name>
                   <fmt-name id="_">
                      <span class="fmt-caption-label">
                         <span class="fmt-element-name">Table</span>
                         <semx element="autonum" source="tableD-1">1</semx>
                      </span>
                      <span class="fmt-caption-delim">—</span>
                      <semx element="name" source="_">Hello</semx>
                   </fmt-name>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Table</span>
                      <semx element="autonum" source="tableD-1">1</semx>
                   </fmt-xref-label>
                   <thead>
                      <tr>
                         <td rowspan="2" align="left">Description</td>
                         <td colspan="4" align="center">Rice sample</td>
                      </tr>
                      <tr>
                         <td align="left">Arborio</td>
                         <td align="center">
                            Drago
                            <fn reference="a" id="_" target="_">
                               <p original-id="_">Parboiled rice.</p>
                               <fmt-fn-label>
                                  <span class="fmt-caption-label">
                                     <sup>
                                        <semx element="autonum" source="_">a</semx>
                                     </sup>
                                  </span>
                               </fmt-fn-label>
                            </fn>
                         </td>
                         <td align="center">
                            Balilla
                            <fn reference="a" id="_" target="_">
                               <p id="_">Parboiled rice.</p>
                               <fmt-fn-label>
                                  <span class="fmt-caption-label">
                                     <sup>
                                        <semx element="autonum" source="_">a</semx>
                                     </sup>
                                  </span>
                               </fmt-fn-label>
                            </fn>
                         </td>
                         <td align="center">Thaibonnet</td>
                      </tr>
                   </thead>
                   <tbody>
                      <tr>
                         <th align="left">
                            <p>
                               Number of laboratories retained after eliminating outliers
                               <br/>
                               Laboratory count
                            </p>
                         </th>
                         <td align="center">13</td>
                         <td align="center">11</td>
                         <td align="center">13</td>
                         <td align="center">13</td>
                      </tr>
                      <tr>
                         <td align="left">Mean value, g/100 g</td>
                         <td align="center">81,2</td>
                         <td align="center">82,0</td>
                         <td align="center">81,8</td>
                         <td align="center">77,7</td>
                      </tr>
                   </tbody>
                   <tfoot>
                      <tr>
                         <td align="left">
                            Reproducibility limit,
                            <stem type="AsciiMath" id="_">R</stem>
                            <fmt-stem type="AsciiMath">
                               <semx element="stem" source="_">R</semx>
                            </fmt-stem>
                            (= 2,83
                            <stem type="AsciiMath" id="_">s_R</stem>
                            <fmt-stem type="AsciiMath">
                               <semx element="stem" source="_">s_R</semx>
                            </fmt-stem>
                            )
                         </td>
                         <td align="center">2,89</td>
                         <td align="center">0,57</td>
                         <td align="center">2,26</td>
                         <td align="center">6,06</td>
                      </tr>
                   </tfoot>
                   <key>
                      <dl>
                         <dt>Drago</dt>
                         <dd>A type of rice</dd>
                      </dl>
                   </key>
                   <note id="B" autonum="">
                      <fmt-name id="_">
                         <span class="fmt-caption-label">
                            <span class="fmt-element-name">NOTE</span>
                         </span>
                         <span class="fmt-label-delim">—</span>
                      </fmt-name>
                      <fmt-xref-label>
                         <span class="fmt-element-name">Note</span>
                      </fmt-xref-label>
                      <fmt-xref-label container="tableD-1">
                         <span class="fmt-xref-container">
                            <span class="fmt-element-name">Table</span>
                            <semx element="autonum" source="tableD-1">1</semx>
                         </span>
                         <span class="fmt-comma">,</span>
                         <span class="fmt-element-name">Note</span>
                      </fmt-xref-label>
                      <p>This is a table about rice</p>
                   </note>
                   <fmt-footnote-container>
                      <fmt-fn-body id="_" target="_" reference="a">
                         <semx element="fn" source="_">
                            <p id="_">
                               <fmt-fn-label>
                                  <span class="fmt-caption-label">
                                     <sup>
                                        <semx element="autonum" source="_">a</semx>
                                     </sup>
                                  </span>
                                  <span class="fmt-caption-delim">
                                     <tab/>
                                  </span>
                               </fmt-fn-label>
                               Parboiled rice.
                            </p>
                         </semx>
                      </fmt-fn-body>
                   </fmt-footnote-container>
                </table>
             </foreword>
          </preface>
       </iso-standard>
    PRESXML

    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input, true)
    expect(strip_guid(pres_output))
      .to be_xml_equivalent_to presxml
    expect(strip_guid(Nokogiri::XML(Metanorma::Ieee::Presentation::XMLConvert
      .new({ hierarchicalassets: true })
      .convert("test", input, true))
      .at("//xmlns:table/xmlns:fmt-name").to_xml))
      .to be_xml_equivalent_to <<~OUTPUT
        <fmt-name id="_">
           <span class="fmt-caption-label">
              <span class="fmt-element-name">Table</span>
              <semx element="autonum" source="A">Preface</semx>
              <span class="fmt-autonum-delim">.</span>
              <semx element="autonum" source="tableD-1">1</semx>
              </span>
              <span class="fmt-caption-delim">—</span>
              <semx element="name" source="_">Hello</semx>
        </fmt-name>
      OUTPUT
  end

  it "processes figures" do
    input = <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
          <preface><foreword id="A">
          <figure id="figureA-1" keep-with-next="true" keep-lines-together="true">
        <name>Split-it-right <em>sample</em> divider<fn reference="1"><p>X</p></fn></name>
        <image src="data:image/gif;base64,R0lGODlhEAAQAMQAAORHHOVSKudfOulrSOp3WOyDZu6QdvCchPGolfO0o/XBs/fNwfjZ0frl3/zy7////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACH5BAkAABAALAAAAAAQABAAAAVVICSOZGlCQAosJ6mu7fiyZeKqNKToQGDsM8hBADgUXoGAiqhSvp5QAnQKGIgUhwFUYLCVDFCrKUE1lBavAViFIDlTImbKC5Gm2hB0SlBCBMQiB0UjIQA7" height="20" width="auto" id="_8357ede4-6d44-4672-bac4-9a85e82ab7f2" mimetype="image/png"/>
        <image src="data:application/xml;base64,PD94bWwgdmVyc2lvbj0iMS4wIj8+Cjw/eG1sLXN0eWxlc2hlZXQgdHlwZT0idGV4dC94c2wiIGhyZWY9Ii4uLy4uLy4uL3hzbC9yZXNfZG9jL2ltZ2ZpbGUueHNsIj8+CjwhRE9DVFlQRSBpbWdmaWxlLmNvbnRlbnQgU1lTVEVNICIuLi8uLi8uLi9kdGQvdGV4dC5lbnQiPgo8aW1nZmlsZS5jb250ZW50IG1vZHVsZT0iZnVuZGFtZW50YWxzX29mX3Byb2R1Y3RfZGVzY3JpcHRpb25fYW5kX3N1cHBvcnQiIGZpbGU9ImFjdGlvbl9zY2hlbWFleHBnMS54bWwiPgo8aW1nIHNyYz0iYWN0aW9uX3NjaGVtYWV4cGcxLmdpZiI+CjxpbWcuYXJlYSBzaGFwZT0icmVjdCIgY29vcmRzPSIyMTAsMTg2LDM0MywyMjciIGhyZWY9Ii4uLy4uL3Jlc291cmNlcy9iYXNpY19hdHRyaWJ1dGVfc2NoZW1hL2Jhc2ljX2F0dHJpYnV0ZV9zY2hlbWEueG1sIiAvPgo8aW1nLmFyZWEgc2hhcGU9InJlY3QiIGNvb3Jkcz0iMTAsMTAsOTYsNTEiIGhyZWY9Ii4uLy4uL3Jlc291cmNlcy9hY3Rpb25fc2NoZW1hL2FjdGlvbl9zY2hlbWEueG1sIiAvPgo8aW1nLmFyZWEgc2hhcGU9InJlY3QiIGNvb3Jkcz0iMjEwLDI2NCwzNTgsMzA1IiBocmVmPSIuLi8uLi9yZXNvdXJjZXMvc3VwcG9ydF9yZXNvdXJjZV9zY2hlbWEvc3VwcG9ydF9yZXNvdXJjZV9zY2hlbWEueG1sIiAvPgo8L2ltZz4KPC9pbWdmaWxlLmNvbnRlbnQ+Cg==" height="20" width="auto" id="_8357ede4-6d44-4672-bac4-9a85e82ab7f2" mimetype="application/xml"/>
        <fn reference="a">
        <p id="_ef2c85b8-5a5a-4ecd-a1e6-92acefaaa852">The time <stem type="AsciiMath">t_90</stem> was estimated to be 18,2 min for this example.</p>
      </fn>
      <key>
        <dl>
        <dt>A</dt>
        <dd><p>B</p></dd>
        </dl>
        </key>
      </figure>
      <figure id="figure-B">
      <pre alt="A B">A &#x3c;
      B</pre>
      </figure>
      <figure id="figure-C" unnumbered="true">
      <pre>A &#x3c;
      B</pre>
      </figure>
          </foreword></preface>
          </iso-standard>
    INPUT
    presxml = <<~OUTPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
         <preface>
            <clause type="toc" id="_" displayorder="1">
               <fmt-title id="_" depth="1">Contents</fmt-title>
            </clause>
            <foreword id="A" displayorder="2">
               <title id="_">Foreword</title>
               <fmt-title id="_" depth="1">
                  <semx element="title" source="_">Foreword</semx>
               </fmt-title>
               <figure id="figureA-1" keep-with-next="true" keep-lines-together="true" autonum="1">
                  <name id="_">
                     Split-it-right
                     <em>sample</em>
                     divider
                     <fn original-id="_" original-reference="1">
                        <p>X</p>
                     </fn>
                  </name>
                  <fmt-name id="_">
                     <span class="fmt-caption-label">
                        <span class="fmt-element-name">Figure</span>
                        <semx element="autonum" source="figureA-1">1</semx>
                     </span>
                     <span class="fmt-caption-delim">—</span>
                     <semx element="name" source="_">
                        Split-it-right
                        <em>sample</em>
                        divider
                        <fn reference="1" id="_" original-reference="1" target="_">
                           <p>X</p>
                           <fmt-fn-label>
                              <span class="fmt-caption-label">
                                 <sup>
                                    <semx element="autonum" source="_">1</semx>
                                 </sup>
                              </span>
                           </fmt-fn-label>
                        </fn>
                     </semx>
                  </fmt-name>
                  <fmt-xref-label>
                     <span class="fmt-element-name">Figure</span>
                     <semx element="autonum" source="figureA-1">1</semx>
                  </fmt-xref-label>
                  <image src="data:image/gif;base64,R0lGODlhEAAQAMQAAORHHOVSKudfOulrSOp3WOyDZu6QdvCchPGolfO0o/XBs/fNwfjZ0frl3/zy7////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACH5BAkAABAALAAAAAAQABAAAAVVICSOZGlCQAosJ6mu7fiyZeKqNKToQGDsM8hBADgUXoGAiqhSvp5QAnQKGIgUhwFUYLCVDFCrKUE1lBavAViFIDlTImbKC5Gm2hB0SlBCBMQiB0UjIQA7" height="20" width="auto" id="_" mimetype="image/png"/>
                  <image src="data:application/xml;base64,PD94bWwgdmVyc2lvbj0iMS4wIj8+Cjw/eG1sLXN0eWxlc2hlZXQgdHlwZT0idGV4dC94c2wiIGhyZWY9Ii4uLy4uLy4uL3hzbC9yZXNfZG9jL2ltZ2ZpbGUueHNsIj8+CjwhRE9DVFlQRSBpbWdmaWxlLmNvbnRlbnQgU1lTVEVNICIuLi8uLi8uLi9kdGQvdGV4dC5lbnQiPgo8aW1nZmlsZS5jb250ZW50IG1vZHVsZT0iZnVuZGFtZW50YWxzX29mX3Byb2R1Y3RfZGVzY3JpcHRpb25fYW5kX3N1cHBvcnQiIGZpbGU9ImFjdGlvbl9zY2hlbWFleHBnMS54bWwiPgo8aW1nIHNyYz0iYWN0aW9uX3NjaGVtYWV4cGcxLmdpZiI+CjxpbWcuYXJlYSBzaGFwZT0icmVjdCIgY29vcmRzPSIyMTAsMTg2LDM0MywyMjciIGhyZWY9Ii4uLy4uL3Jlc291cmNlcy9iYXNpY19hdHRyaWJ1dGVfc2NoZW1hL2Jhc2ljX2F0dHJpYnV0ZV9zY2hlbWEueG1sIiAvPgo8aW1nLmFyZWEgc2hhcGU9InJlY3QiIGNvb3Jkcz0iMTAsMTAsOTYsNTEiIGhyZWY9Ii4uLy4uL3Jlc291cmNlcy9hY3Rpb25fc2NoZW1hL2FjdGlvbl9zY2hlbWEueG1sIiAvPgo8aW1nLmFyZWEgc2hhcGU9InJlY3QiIGNvb3Jkcz0iMjEwLDI2NCwzNTgsMzA1IiBocmVmPSIuLi8uLi9yZXNvdXJjZXMvc3VwcG9ydF9yZXNvdXJjZV9zY2hlbWEvc3VwcG9ydF9yZXNvdXJjZV9zY2hlbWEueG1sIiAvPgo8L2ltZz4KPC9pbWdmaWxlLmNvbnRlbnQ+Cg==" height="20" width="auto" id="_" mimetype="application/xml"/>
                  <fn reference="a" id="_" target="_">
                     <p original-id="_">
                        The time
                        <stem type="AsciiMath" id="_">t_90</stem>
                        <fmt-stem type="AsciiMath">
                           <semx element="stem" source="_">t_90</semx>
                        </fmt-stem>
                        was estimated to be 18,2 min for this example.
                     </p>
                     <fmt-fn-label>
                        <span class="fmt-caption-label">
                           <sup>
                              <semx element="autonum" source="_">a</semx>
                           </sup>
                        </span>
                     </fmt-fn-label>
                  </fn>
                     <key class="formula_dl">
                     <name>Key</name>
               <dl>
                     <dt>
                        <p>
                           <fmt-fn-label>
                              <span class="fmt-caption-label">
                                 <sup>
                                    <semx element="autonum" source="_">a</semx>
                                 </sup>
                              </span>
                           </fmt-fn-label>
                        </p>
                     </dt>
                     <dd>
                        <fmt-fn-body id="_" target="_" reference="a">
                           <semx element="fn" source="_">
                              <p id="_">
                                 The time
                                 <stem type="AsciiMath" id="_">t_90</stem>
                                 <fmt-stem type="AsciiMath">
                                    <semx element="stem" source="_">t_90</semx>
                                 </fmt-stem>
                                 was estimated to be 18,2 min for this example.
                              </p>
                           </semx>
                        </fmt-fn-body>
                     </dd>
                     <dt>A</dt>
                     <dd>
                        <p>B</p>
                     </dd>
                  </dl>
                  </key>
               </figure>
               <figure id="figure-B" autonum="2">
                  <fmt-name id="_">
                     <span class="fmt-caption-label">
                        <span class="fmt-element-name">Figure</span>
                        <semx element="autonum" source="figure-B">2</semx>
                     </span>
                  </fmt-name>
                  <fmt-xref-label>
                     <span class="fmt-element-name">Figure</span>
                     <semx element="autonum" source="figure-B">2</semx>
                  </fmt-xref-label>
                  <pre alt="A B">A &lt;
      B</pre>
               </figure>
               <figure id="figure-C" unnumbered="true">
                  <pre>A &lt;
      B</pre>
               </figure>
            </foreword>
         </preface>
         <fmt-footnote-container>
            <fmt-fn-body id="_" target="_" reference="1">
               <semx element="fn" source="_">
                  <p>
                     <fmt-fn-label>
                        <span class="fmt-caption-label">
                           <sup>
                              <semx element="autonum" source="_">1</semx>
                           </sup>
                        </span>
                        <span class="fmt-caption-delim">
                           <tab/>
                        </span>
                     </fmt-fn-label>
                     X
                  </p>
               </semx>
            </fmt-fn-body>
         </fmt-footnote-container>
      </iso-standard>
    OUTPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input, true)
    expect(strip_guid(pres_output)
      .gsub("&lt;", "&#x3c;"))
      .to be_xml_equivalent_to presxml
    output = <<~OUTPUT
          <fmt-name id="_">
         <span class="fmt-caption-label">
            <span class="fmt-element-name">Figure</span>
            <semx element="autonum" source="A">Preface</semx>
            <span class="fmt-autonum-delim">.</span>
            <semx element="autonum" source="figureA-1">1</semx>
         </span>
         <span class="fmt-caption-delim">—</span>
         <semx element="name" source="_">
            Split-it-right
            <em>sample</em>
            divider
            <fn reference="1" id="_" original-reference="1" target="_">
               <p>X</p>
               <fmt-fn-label>
                  <span class="fmt-caption-label">
                     <sup>
                        <semx element="autonum" source="_">1</semx>
                     </sup>
                  </span>
               </fmt-fn-label>
            </fn>
         </semx>
      </fmt-name>
    OUTPUT
    expect(strip_guid(Nokogiri::XML(Metanorma::Ieee::Presentation::XMLConvert
     .new({ hierarchicalassets: true })
     .convert("test", input, true))
     .at("//xmlns:figure/xmlns:fmt-name").to_xml))
      .to be_xml_equivalent_to output
  end

  it "processes sequences of notes" do
    input = <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
          <sections>
          <clause id="a"><title>First</title>
          <note id="note1">
        <p id="_f06fd0d1-a203-4f3d-a515-0bdba0f8d83f">First note.</p>
      </note>
          <note id="note2">
        <p id="_f06fd0d1-a203-4f3d-a515-0bdba0f8d83a">Second note.</p>
      </note>
          </clause>
          <clause id="b"><title>First</title>
          <note id="note3">
        <p id="_f06fd0d1-a203-4f3d-a515-0bdba0f8d83b">Third note.</p>
      </note>
      </clause>
        </sections>
          </iso-standard>
    INPUT
    presxml = <<~OUTPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
          <preface>
             <clause type="toc" id="_" displayorder="1">
                <fmt-title id="_" depth="1">Contents</fmt-title>
             </clause>
          </preface>
          <sections>
             <clause id="a" displayorder="2">
                <title id="_">First</title>
                <fmt-title id="_" depth="1">
                   <span class="fmt-caption-label">
                      <semx element="autonum" source="a">1</semx>
                      <span class="fmt-clause-delim">.</span>
                   </span>
                   <span class="fmt-caption-delim">
                      <tab/>
                   </span>
                   <semx element="title" source="_">First</semx>
                </fmt-title>
                <fmt-xref-label>
                   <span class="fmt-element-name">Clause</span>
                   <semx element="autonum" source="a">1</semx>
                </fmt-xref-label>
                <note id="note1" autonum="1">
                   <fmt-name id="_">
                      <span class="fmt-caption-label">
                         <span class="fmt-element-name">NOTE</span>
                         <semx element="autonum" source="note1">1</semx>
                      </span>
                      <span class="fmt-label-delim">—</span>
                   </fmt-name>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Note</span>
                      <semx element="autonum" source="note1">1</semx>
                   </fmt-xref-label>
                   <fmt-xref-label container="a">
                      <span class="fmt-xref-container">
                         <span class="fmt-element-name">Clause</span>
                         <semx element="autonum" source="a">1</semx>
                      </span>
                      <span class="fmt-comma">,</span>
                      <span class="fmt-element-name">Note</span>
                      <semx element="autonum" source="note1">1</semx>
                   </fmt-xref-label>
                   <p id="_">First note.</p>
                </note>
                <note id="note2" autonum="2">
                   <fmt-name id="_">
                      <span class="fmt-caption-label">
                         <span class="fmt-element-name">NOTE</span>
                         <semx element="autonum" source="note2">2</semx>
                      </span>
                      <span class="fmt-label-delim">—</span>
                   </fmt-name>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Note</span>
                      <semx element="autonum" source="note2">2</semx>
                   </fmt-xref-label>
                   <fmt-xref-label container="a">
                      <span class="fmt-xref-container">
                         <span class="fmt-element-name">Clause</span>
                         <semx element="autonum" source="a">1</semx>
                      </span>
                      <span class="fmt-comma">,</span>
                      <span class="fmt-element-name">Note</span>
                      <semx element="autonum" source="note2">2</semx>
                   </fmt-xref-label>
                   <p id="_">Second note.</p>
                </note>
             </clause>
             <clause id="b" displayorder="3">
                <title id="_">First</title>
                <fmt-title id="_" depth="1">
                   <span class="fmt-caption-label">
                      <semx element="autonum" source="b">2</semx>
                      <span class="fmt-clause-delim">.</span>
                   </span>
                   <span class="fmt-caption-delim">
                      <tab/>
                   </span>
                   <semx element="title" source="_">First</semx>
                </fmt-title>
                <fmt-xref-label>
                   <span class="fmt-element-name">Clause</span>
                   <semx element="autonum" source="b">2</semx>
                </fmt-xref-label>
                <note id="note3" autonum="">
                   <fmt-name id="_">
                      <span class="fmt-caption-label">
                         <span class="fmt-element-name">NOTE</span>
                      </span>
                      <span class="fmt-label-delim">—</span>
                   </fmt-name>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Note</span>
                   </fmt-xref-label>
                   <fmt-xref-label container="b">
                      <span class="fmt-xref-container">
                         <span class="fmt-element-name">Clause</span>
                         <semx element="autonum" source="b">2</semx>
                      </span>
                      <span class="fmt-comma">,</span>
                      <span class="fmt-element-name">Note</span>
                   </fmt-xref-label>
                   <p id="_">Third note.</p>
                </note>
             </clause>
          </sections>
       </iso-standard>
    OUTPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input, true)
    expect(strip_guid(pres_output)
       .gsub("&lt;", "&#x3c;"))
      .to be_xml_equivalent_to presxml
  end

  it "processes examples" do
    input = <<~INPUT
      <iso-standard xmlns='http://riboseinc.com/isoxml' type="presentation">
        <preface>
          <foreword id="A"><title>Foreword</title>
            <example id='samplecode' keep-with-next='true' keep-lines-together='true'>
              <p>Hello</p>
              <sourcecode id='X'>
                <name>Sample</name>
              </sourcecode>
            </example>
          </foreword>
        </preface>
      </iso-standard>
    INPUT
    presxml = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
         <preface>
            <clause type="toc" id="_" displayorder="1">
               <fmt-title id="_" depth="1">Contents</fmt-title>
            </clause>
            <foreword id="A" displayorder="2">
               <title id="_">Foreword</title>
               <fmt-title id="_" depth="1">
                     <semx element="title" source="_">Foreword</semx>
               </fmt-title>
               <example id="samplecode" keep-with-next="true" keep-lines-together="true" autonum="">
                  <fmt-name id="_">
                     <em>
                        <span class="fmt-caption-label">
                           <span class="fmt-element-name">Example</span>
                        </span>
                     </em>
                     <em>
                        <span class="fmt-caption-delim">:</span>
                     </em>
                  </fmt-name>
                  <fmt-xref-label>
                     <span class="fmt-element-name">Example</span>
                  </fmt-xref-label>
                              <fmt-xref-label container="A">
              <span class="fmt-xref-container">
                 <semx element="foreword" source="A">Foreword</semx>
              </span>
              <span class="fmt-comma">,</span>
              <span class="fmt-element-name">Example</span>
           </fmt-xref-label>
                  <p>Hello</p>
                  <sourcecode id="X">
                     <name id="_">Sample</name>
                     <fmt-name id="_">
                           <semx element="name" source="_">Sample</semx>
                     </fmt-name>
                                    <fmt-sourcecode id="_">

       </fmt-sourcecode>
                  </sourcecode>
               </example>
            </foreword>
         </preface>
      </iso-standard>
    INPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input, true)
    expect(strip_guid(pres_output
       .gsub("&lt;", "&#x3c;")))
      .to be_xml_equivalent_to presxml
  end

  it "process formulae" do
    input = <<~INPUT
             <iso-standard xmlns="http://riboseinc.com/isoxml"  type='presentation'>
          <preface><foreword id="A" displayorder="1">
          <formula id="_be9158af-7e93-4ee2-90c5-26d31c181934" unnumbered="true"  keep-with-next="true" keep-lines-together="true">
        <stem type="AsciiMath">r = 1 %</stem>
        <key>
        <p>Introductory paragraph</p>
      <dl id="_e4fe94fe-1cde-49d9-b1ad-743293b7e21d">
        <dt>
          <stem type="AsciiMath">r</stem>
        </dt>
        <dd>
          <p id="_1b99995d-ff03-40f5-8f2e-ab9665a69b77">is the repeatability limit.</p>
        </dd>
      </dl>
      </key>
          <note id="_83083c7a-6c85-43db-a9fa-4d8edd0c9fc0">
        <p id="_511aaa98-4116-42af-8e5b-c87cdf5bfdc8">[durationUnits] is essentially a duration statement without the "P" prefix. "P" is unnecessary because between "G" and "U" duration is always expressed.</p>
      </note>
          </formula>
          <formula id="_be9158af-7e93-4ee2-90c5-26d31c181935">
        <stem type="AsciiMath">r = 1 %</stem>
        </formula>
          </foreword></preface>
          </iso-standard>
    INPUT
    presxml = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
         <preface>
            <clause type="toc" id="_" displayorder="1">
               <fmt-title id="_" depth="1">Contents</fmt-title>
            </clause>
            <foreword id="A" displayorder="2">
               <title id="_">Foreword</title>
               <fmt-title id="_" depth="1">
                  <semx element="title" source="_">Foreword</semx>
               </fmt-title>
               <formula id="_" unnumbered="true" keep-with-next="true" keep-lines-together="true">
                  <stem type="AsciiMath" id="_">r = 1 %</stem>
                  <fmt-stem type="AsciiMath">
                     <semx element="stem" source="_">r = 1 %</semx>
                  </fmt-stem>
                  <p keep-with-next="true">where</p>
                   <key class="formula_dl">
                   <p>Introductory paragraph</p>
               <dl id="_">
                     <dt>
                        <stem type="AsciiMath" id="_">r</stem>
                        <fmt-stem type="AsciiMath">
                           <semx element="stem" source="_">r</semx>
                        </fmt-stem>
                     </dt>
                     <dd>
                        <p id="_">is the repeatability limit.</p>
                     </dd>
                  </dl>
                  </key>
                  <note id="_" autonum="">
                     <fmt-name id="_">
                        <span class="fmt-caption-label">
                           <span class="fmt-element-name">NOTE</span>
                        </span>
                        <span class="fmt-label-delim">—</span>
                     </fmt-name>
                     <fmt-xref-label>
                        <span class="fmt-element-name">Note</span>
                     </fmt-xref-label>
                     <fmt-xref-label container="A">
                        <span class="fmt-xref-container">
                           <semx element="foreword" source="A">Foreword</semx>
                        </span>
                        <span class="fmt-comma">,</span>
                        <span class="fmt-element-name">Note</span>
                     </fmt-xref-label>
                     <p id="_">[durationUnits] is essentially a duration statement without the "P" prefix. "P" is unnecessary because between "G" and "U" duration is always expressed.</p>
                  </note>
               </formula>
               <formula id="_" autonum="1">
                  <fmt-name id="_">
                     <span class="fmt-caption-label">
                        <span class="fmt-autonum-delim">(</span>
                        1
                        <span class="fmt-autonum-delim">)</span>
                     </span>
                  </fmt-name>
                  <fmt-xref-label>
                     <span class="fmt-element-name">Equation</span>
                     <span class="fmt-autonum-delim">(</span>
                     <semx element="autonum" source="_">1</semx>
                     <span class="fmt-autonum-delim">)</span>
                  </fmt-xref-label>
                  <stem type="AsciiMath" id="_">r = 1 %</stem>
                  <fmt-stem type="AsciiMath">
                     <semx element="stem" source="_">r = 1 %</semx>
                  </fmt-stem>
               </formula>
            </foreword>
         </preface>
      </iso-standard>
    INPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert
      .new(presxml_options)
      .convert("test", input, true)
    expect(strip_guid(pres_output))
      .to be_xml_equivalent_to presxml
  end

  it "processes amend blocks" do
    input = <<~INPUT
      <standard-document xmlns='https://www.metanorma.org/ns/standoc'>
           <bibdata type='standard'>
             <title language='en' format='text/plain'>Document title</title>
             <language>en</language>
             <script>Latn</script>
             <status>
               <stage>published</stage>
             </status>
             <copyright>
               <from>2020</from>
             </copyright>
             <ext>
               <doctype>article</doctype>
             </ext>
           </bibdata>
           <sections>
             <clause id='A' inline-header='false' obligation='normative'>
               <title>Change Clause</title>
               <amend id='B' change='modify' path='//table[2]' path_end='//table[2]/following-sibling:example[1]' title='Change'>
                 <autonumber type='table'>2</autonumber>
                 <autonumber type='example'>A.7</autonumber>
                 <description>
                   <p id='C'>
                     <em>
                       This table contains information on polygon cells which are not
                       included in ISO 10303-52. Remove table 2 completely and replace
                       with:
                     </em>
                   </p>
                 </description>
                                  <newcontent id='D'>
                   <table id='E'>
                     <name>Edges of triangle and quadrilateral cells</name>
                     <tbody>
                       <tr>
                         <th colspan='2' valign='middle' align='center'>triangle</th>
                         <th colspan='2' valign='middle' align='center'>quadrilateral</th>
                       </tr>
                       <tr>
                         <td valign='middle' align='center'>edge</td>
                         <td valign='middle' align='center'>vertices</td>
                         <td valign='middle' align='center'>edge</td>
                         <td valign='middle' align='center'>vertices</td>
                       </tr>
                       <tr>
                         <td valign='middle' align='center'>1</td>
                         <td valign='middle' align='center'>1, 2</td>
                         <td valign='middle' align='center'>1</td>
                         <td valign='middle' align='center'>1, 2</td>
                       </tr>
                       <tr>
                         <td valign='middle' align='center'>2</td>
                         <td valign='middle' align='center'>2, 3</td>
                         <td valign='middle' align='center'>2</td>
                         <td valign='middle' align='center'>2, 3</td>
                       </tr>
                       <tr>
                         <td valign='middle' align='center'>3</td>
                         <td valign='middle' align='center'>3, 1</td>
                         <td valign='middle' align='center'>3</td>
                         <td valign='middle' align='center'>3, 4</td>
                       </tr>
                       <tr>
                         <td valign='top' align='left'/>
                         <td valign='top' align='left'/>
                         <td valign='middle' align='center'>4</td>
                         <td valign='middle' align='center'>4, 1</td>
                       </tr>
                     </tbody>
                   </table>
                   <figure id="H"><name>Figure</name></figure>
                   <example id='F'>
                     <p id='G'>This is not generalised further.</p>
                   </example>
                 </newcontent>
               </amend>
             </clause>
           </sections>
         </standard-document>
    INPUT
    presxml = <<~OUTPUT
      <clause id="A" inline-header="false" obligation="normative" displayorder="2">
         <title id="_">Change Clause</title>
         <fmt-title depth="1" id="_">
            <span class="fmt-caption-label">
               <semx element="autonum" source="A">1</semx>
               <span class="fmt-clause-delim">.</span>
            </span>
            <span class="fmt-caption-delim">
               <tab/>
            </span>
            <semx element="title" source="_">Change Clause</semx>
         </fmt-title>
         <fmt-xref-label>
            <span class="fmt-element-name">Clause</span>
            <semx element="autonum" source="A">1</semx>
         </fmt-xref-label>
         <amend id="B" change="modify" path="//table[2]" path_end="//table[2]/following-sibling:example[1]" title="Change">
            <autonumber type="table">2</autonumber>
            <autonumber type="example">A.7</autonumber>
            <description>
               <p original-id="C">
                  <strong>
                     <em>
                       This table contains information on polygon cells which are not
                       included in ISO 10303-52. Remove table 2 completely and replace
                       with:
                     </em>
                  </strong>
               </p>
            </description>
            <newcontent original-id="D">
               <table number="2" original-id="E">
                  <name>Edges of triangle and quadrilateral cells</name>
                  <tbody>
                     <tr>
                        <th colspan="2" valign="middle" align="center">triangle</th>
                        <th colspan="2" valign="middle" align="center">quadrilateral</th>
                     </tr>
                     <tr>
                        <td valign="middle" align="center">edge</td>
                        <td valign="middle" align="center">vertices</td>
                        <td valign="middle" align="center">edge</td>
                        <td valign="middle" align="center">vertices</td>
                     </tr>
                     <tr>
                        <td valign="middle" align="center">1</td>
                        <td valign="middle" align="center">1, 2</td>
                        <td valign="middle" align="center">1</td>
                        <td valign="middle" align="center">1, 2</td>
                     </tr>
                     <tr>
                        <td valign="middle" align="center">2</td>
                        <td valign="middle" align="center">2, 3</td>
                        <td valign="middle" align="center">2</td>
                        <td valign="middle" align="center">2, 3</td>
                     </tr>
                     <tr>
                        <td valign="middle" align="center">3</td>
                        <td valign="middle" align="center">3, 1</td>
                        <td valign="middle" align="center">3</td>
                        <td valign="middle" align="center">3, 4</td>
                     </tr>
                     <tr>
                        <td valign="top" align="left"/>
                        <td valign="top" align="left"/>
                        <td valign="middle" align="center">4</td>
                        <td valign="middle" align="center">4, 1</td>
                     </tr>
                  </tbody>
               </table>
               <figure unnumbered="true" original-id="H">
                  <name>Figure</name>
               </figure>
               <example number="A.7" original-id="F">
                  <p original-id="G">This is not generalised further.</p>
               </example>
            </newcontent>
         </amend>
         <semx element="amend" source="B">
            <p id="C">
               <strong>
                  <em>
                       This table contains information on polygon cells which are not
                       included in ISO 10303-52. Remove table 2 completely and replace
                       with:
                     </em>
               </strong>
            </p>
            <quote id="D" type="newcontent">
               <table id="E" number="2" autonum="2">
                  <name id="_">Edges of triangle and quadrilateral cells</name>
                  <fmt-name id="_">
                     <span class="fmt-caption-label">
                        <span class="fmt-element-name">Table</span>
                        <semx element="autonum" source="E">2</semx>
                     </span>
                     <span class="fmt-caption-delim">—</span>
                     <semx element="name" source="_">Edges of triangle and quadrilateral cells</semx>
                  </fmt-name>
                  <fmt-xref-label>
                     <span class="fmt-element-name">Table</span>
                     <semx element="autonum" source="E">2</semx>
                  </fmt-xref-label>
                  <tbody>
                     <tr>
                        <th colspan="2" valign="middle" align="center">triangle</th>
                        <th colspan="2" valign="middle" align="center">quadrilateral</th>
                     </tr>
                     <tr>
                        <td valign="middle" align="center">edge</td>
                        <td valign="middle" align="center">vertices</td>
                        <td valign="middle" align="center">edge</td>
                        <td valign="middle" align="center">vertices</td>
                     </tr>
                     <tr>
                        <td valign="middle" align="center">1</td>
                        <td valign="middle" align="center">1, 2</td>
                        <td valign="middle" align="center">1</td>
                        <td valign="middle" align="center">1, 2</td>
                     </tr>
                     <tr>
                        <td valign="middle" align="center">2</td>
                        <td valign="middle" align="center">2, 3</td>
                        <td valign="middle" align="center">2</td>
                        <td valign="middle" align="center">2, 3</td>
                     </tr>
                     <tr>
                        <td valign="middle" align="center">3</td>
                        <td valign="middle" align="center">3, 1</td>
                        <td valign="middle" align="center">3</td>
                        <td valign="middle" align="center">3, 4</td>
                     </tr>
                     <tr>
                        <td valign="top" align="left"/>
                        <td valign="top" align="left"/>
                        <td valign="middle" align="center">4</td>
                        <td valign="middle" align="center">4, 1</td>
                     </tr>
                  </tbody>
               </table>
               <figure id="H" unnumbered="true">
                  <name id="_">Figure</name>
                  <fmt-name id="_">
                     <semx element="name" source="_">Figure</semx>
                  </fmt-name>
               </figure>
               <example id="F" number="A.7" autonum="A.7">
                  <fmt-name id="_">
                     <em>
                        <span class="fmt-caption-label">
                           <span class="fmt-element-name">Example</span>
                           <semx element="autonum" source="F">A.7</semx>
                        </span>
                     </em>
                     <em>
                        <span class="fmt-caption-delim">:</span>
                     </em>
                  </fmt-name>
                  <fmt-xref-label>
                     <span class="fmt-element-name">Example</span>
                     <semx element="autonum" source="F">A.7</semx>
                  </fmt-xref-label>
                  <fmt-xref-label container="A">
                     <span class="fmt-xref-container">
                        <span class="fmt-element-name">Clause</span>
                        <semx element="autonum" source="A">1</semx>
                     </span>
                     <span class="fmt-comma">,</span>
                     <span class="fmt-element-name">Example</span>
                     <semx element="autonum" source="F">A.7</semx>
                  </fmt-xref-label>
                  <p id="G">This is not generalised further.</p>
               </example>
            </quote>
         </semx>
      </clause>
    OUTPUT
    expect(strip_guid(Nokogiri::XML(
      Metanorma::Ieee::Presentation::XMLConvert.new(presxml_options)
      .convert("test", input, true),
    ).at("//xmlns:clause[@id = 'A']").to_xml))
      .to be_xml_equivalent_to presxml
  end

  it "processes unordered lists" do
    input = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml">
           <preface>
           <clause type="toc" id="_" displayorder="1"> <fmt-title id="_" depth="1">Table of contents</fmt-title> </clause>
           <foreword displayorder="2" id="fwd"><fmt-title id="_">Foreword</fmt-title>
           <ul id="_61961034-0fb1-436b-b281-828857a59ddb"  keep-with-next="true" keep-lines-together="true">
           <name>Caption</name>
         <li>
           <p id="_cb370dd3-8463-4ec7-aa1a-96f644e2e9a2">Level 1</p>
         </li>
         <li>
           <p id="_60eb765c-1f6c-418a-8016-29efa06bf4f9">deletion of 4.3.</p>
           <ul id="_61961034-0fb1-436b-b281-828857a59ddc"  keep-with-next="true" keep-lines-together="true">
           <li>
           <p id="_cb370dd3-8463-4ec7-aa1a-96f644e2e9a3">Level 2</p>
           <ul id="_61961034-0fb1-436b-b281-828857a59ddc"  keep-with-next="true" keep-lines-together="true">
           <li>
           <p id="_cb370dd3-8463-4ec7-aa1a-96f644e2e9a3">Level 3</p>
           <ul id="_61961034-0fb1-436b-b281-828857a59ddc"  keep-with-next="true" keep-lines-together="true">
           <li>
           <p id="_cb370dd3-8463-4ec7-aa1a-96f644e2e9a3">Level 4</p>
         </li>
         </ul>
         </li>
         </ul>
         </li>
           </ul>
         </li>
       </ul>
       </foreword></preface>
       </iso-standard>
    INPUT
    presxml = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
         <preface>
            <foreword displayorder="1" id="fwd">
               <title id="_">Foreword</title>
               <fmt-title id="_" depth="1">Foreword</fmt-title>
               <ul id="_" keep-with-next="true" keep-lines-together="true">
                  <name id="_">Caption</name>
                  <fmt-name id="_">
                     <semx element="name" source="_">Caption</semx>
                  </fmt-name>
                  <li id="_">
                     <fmt-name id="_">
                        <semx element="autonum" source="_">—</semx>
                     </fmt-name>
                     <p id="_">Level 1</p>
                  </li>
                  <li id="_">
                     <fmt-name id="_">
                        <semx element="autonum" source="_">—</semx>
                     </fmt-name>
                     <p id="_">deletion of 4.3.</p>
                     <ul id="_" keep-with-next="true" keep-lines-together="true">
                        <li id="_">
                           <fmt-name id="_">
                              <semx element="autonum" source="_">—</semx>
                           </fmt-name>
                           <p id="_">Level 2</p>
                           <ul id="_" keep-with-next="true" keep-lines-together="true">
                              <li id="_">
                                 <fmt-name id="_">
                                    <semx element="autonum" source="_">—</semx>
                                 </fmt-name>
                                 <p id="_">Level 3</p>
                                 <ul id="_" keep-with-next="true" keep-lines-together="true">
                                    <li id="_">
                                       <fmt-name id="_">
                                          <semx element="autonum" source="_">—</semx>
                                       </fmt-name>
                                       <p id="_">Level 4</p>
                                    </li>
                                 </ul>
                              </li>
                           </ul>
                        </li>
                     </ul>
                  </li>
               </ul>
            </foreword>
            <clause type="toc" id="_" displayorder="2">
               <fmt-title id="_" depth="1">Table of contents</fmt-title>
            </clause>
         </preface>
      </iso-standard>
    INPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert.new({})
      .convert("test", input, true)
    expect(strip_guid(pres_output
      .sub(%r{<metanorma-extension>.*</metanorma-extension>}m, "")))
      .to be_xml_equivalent_to presxml
    presxml = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
         <bibdata>
            <ext>
               <doctype>whitepaper</doctype>
            </ext>
         </bibdata>
         <preface>
            <foreword displayorder="1" id="fwd">
               <title id="_">Foreword</title>
               <fmt-title id="_" depth="1">Foreword</fmt-title>
               <ul id="_" keep-with-next="true" keep-lines-together="true">
                  <name id="_">Caption</name>
                  <fmt-name id="_">
                     <semx element="name" source="_">Caption</semx>
                  </fmt-name>
                  <li id="_">
                     <fmt-name id="_">
                        <semx element="autonum" source="_">▪</semx>
                     </fmt-name>
                     <p id="_">Level 1</p>
                  </li>
                  <li id="_">
                     <fmt-name id="_">
                        <semx element="autonum" source="_">▪</semx>
                     </fmt-name>
                     <p id="_">deletion of 4.3.</p>
                     <ul id="_" keep-with-next="true" keep-lines-together="true">
                        <li id="_">
                           <fmt-name id="_">
                              <semx element="autonum" source="_">—</semx>
                           </fmt-name>
                           <p id="_">Level 2</p>
                           <ul id="_" keep-with-next="true" keep-lines-together="true">
                              <li id="_">
                                 <fmt-name id="_">
                                    <semx element="autonum" source="_">▪</semx>
                                 </fmt-name>
                                 <p id="_">Level 3</p>
                                 <ul id="_" keep-with-next="true" keep-lines-together="true">
                                    <li id="_">
                                       <fmt-name id="_">
                                          <semx element="autonum" source="_">—</semx>
                                       </fmt-name>
                                       <p id="_">Level 4</p>
                                    </li>
                                 </ul>
                              </li>
                           </ul>
                        </li>
                     </ul>
                  </li>
               </ul>
            </foreword>
            <clause type="toc" id="_" displayorder="2">
               <fmt-title id="_" depth="1">Table of contents</fmt-title>
            </clause>
         </preface>
      </iso-standard>
    INPUT
    input = input.sub("<preface>",
                      "<bibdata><ext><doctype>whitepaper</doctype></ext></bibdata><preface>")
    pres_output = Metanorma::Ieee::Presentation::XMLConvert.new({})
      .convert("test", input, true)
    expect(strip_guid(pres_output
                                       .sub(%r{<localized-strings>.*</localized-strings>}m, "")
      .sub(%r{<metanorma-extension>.*</metanorma-extension>}m, "")))
      .to be_xml_equivalent_to presxml
  end

  it "processes ordered lists" do
    input = <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
          <preface>
          <foreword id="_" displayorder="2">
          <ol id="_ae34a226-aab4-496d-987b-1aa7b6314026" type="alphabet"  keep-with-next="true" keep-lines-together="true">
          <name>Caption</name>
        <li>
          <p id="_0091a277-fb0e-424a-aea8-f0001303fe78">Level 1</p>
          </li>
          </ol>
        <ol id="A">
        <li>
          <p id="_0091a277-fb0e-424a-aea8-f0001303fe78">Level 1</p>
          </li>
        <li>
          <p id="_8a7b6299-db05-4ff8-9de7-ff019b9017b2">Level 1</p>
        <ol>
        <li>
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 2</p>
        <ol>
        <li>
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 3</p>
        <ol>
        <li>
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 4</p>
        </li>
        </ol>
        </li>
        </ol>
        </li>
        </ol>
        </li>
        </ol>
        <ol id="B">
        <li>
          <p id="_0091a277-fb0e-424a-aea8-f0001303fe78">Level 1</p>
          </li>
        <li>
          <p id="_8a7b6299-db05-4ff8-9de7-ff019b9017b2">Level 1</p>
        <ol>
        <li>
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 2</p>
        <ol>
        <li>
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 3</p>
        <ol>
        <li>
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 4</p>
        </li>
        </ol>
        </li>
        </ol>
        </li>
        </ol>
        </li>
        </ol>
        <ol id="C">
        <li>
          <p id="_0091a277-fb0e-424a-aea8-f0001303fe78">Level 1</p>
          </li>
        <li>
          <p id="_8a7b6299-db05-4ff8-9de7-ff019b9017b2">Level 1</p>
        <ol>
        <li>
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 2</p>
        <ol>
        <li>
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 3</p>
        <ol>
        <li>
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 4</p>
        </li>
        </ol>
        </li>
        </ol>
        </li>
        </ol>
        </li>
        </ol>
      </foreword></preface>
      </iso-standard>
    INPUT
    presxml = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
         <preface>
            <clause type="toc" id="_" displayorder="1">
               <fmt-title depth="1" id="_">Contents</fmt-title>
            </clause>
            <foreword id="_" displayorder="2">
               <title id="_">Foreword</title>
               <fmt-title depth="1" id="_">
                  <semx element="title" source="_">Foreword</semx>
               </fmt-title>
               <ol id="_" type="alphabet" keep-with-next="true" keep-lines-together="true" autonum="1">
                  <name id="_">Caption</name>
                  <fmt-name id="_">
              <semx element="name" source="_">Caption</semx>
           </fmt-name>
                  <li id="_">
                     <fmt-name id="_">
                        <semx element="autonum" source="_">a</semx>
                        <span class="fmt-label-delim">)</span>
                     </fmt-name>
                     <p id="_">Level 1</p>
                  </li>
               </ol>
               <ol id="A" type="arabic">
                  <li id="_">
                     <fmt-name id="_">
                        <semx element="autonum" source="_">1</semx>
                        <span class="fmt-label-delim">)</span>
                     </fmt-name>
                     <p id="_">Level 1</p>
                  </li>
                  <li id="_">
                     <fmt-name id="_">
                        <semx element="autonum" source="_">2</semx>
                        <span class="fmt-label-delim">)</span>
                     </fmt-name>
                     <p id="_">Level 1</p>
                     <ol type="roman">
                        <li id="_">
                           <fmt-name id="_">
                              <semx element="autonum" source="_">i</semx>
                              <span class="fmt-label-delim">)</span>
                           </fmt-name>
                           <p id="_">Level 2</p>
                           <ol type="alphabet">
                              <li id="_">
                                 <fmt-name id="_">
                                    <semx element="autonum" source="_">a</semx>
                                    <span class="fmt-label-delim">)</span>
                                 </fmt-name>
                                 <p id="_">Level 3</p>
                                 <ol type="arabic">
                                    <li id="_">
                                       <fmt-name id="_">
                                          <semx element="autonum" source="_">1</semx>
                                          <span class="fmt-label-delim">)</span>
                                       </fmt-name>
                                       <p id="_">Level 4</p>
                                    </li>
                                 </ol>
                              </li>
                           </ol>
                        </li>
                     </ol>
                  </li>
               </ol>
               <ol id="B" type="roman">
                  <li id="_">
                     <fmt-name id="_">
                        <semx element="autonum" source="_">i</semx>
                        <span class="fmt-label-delim">)</span>
                     </fmt-name>
                     <p id="_">Level 1</p>
                  </li>
                  <li id="_">
                     <fmt-name id="_">
                        <semx element="autonum" source="_">ii</semx>
                        <span class="fmt-label-delim">)</span>
                     </fmt-name>
                     <p id="_">Level 1</p>
                     <ol type="alphabet">
                        <li id="_">
                           <fmt-name id="_">
                              <semx element="autonum" source="_">a</semx>
                              <span class="fmt-label-delim">)</span>
                           </fmt-name>
                           <p id="_">Level 2</p>
                           <ol type="arabic">
                              <li id="_">
                                 <fmt-name id="_">
                                    <semx element="autonum" source="_">1</semx>
                                    <span class="fmt-label-delim">)</span>
                                 </fmt-name>
                                 <p id="_">Level 3</p>
                                 <ol type="roman">
                                    <li id="_">
                                       <fmt-name id="_">
                                          <semx element="autonum" source="_">i</semx>
                                          <span class="fmt-label-delim">)</span>
                                       </fmt-name>
                                       <p id="_">Level 4</p>
                                    </li>
                                 </ol>
                              </li>
                           </ol>
                        </li>
                     </ol>
                  </li>
               </ol>
               <ol id="C" type="alphabet">
                  <li id="_">
                     <fmt-name id="_">
                        <semx element="autonum" source="_">a</semx>
                        <span class="fmt-label-delim">)</span>
                     </fmt-name>
                     <p id="_">Level 1</p>
                  </li>
                  <li id="_">
                     <fmt-name id="_">
                        <semx element="autonum" source="_">b</semx>
                        <span class="fmt-label-delim">)</span>
                     </fmt-name>
                     <p id="_">Level 1</p>
                     <ol type="arabic">
                        <li id="_">
                           <fmt-name id="_">
                              <semx element="autonum" source="_">1</semx>
                              <span class="fmt-label-delim">)</span>
                           </fmt-name>
                           <p id="_">Level 2</p>
                           <ol type="roman">
                              <li id="_">
                                 <fmt-name id="_">
                                    <semx element="autonum" source="_">i</semx>
                                    <span class="fmt-label-delim">)</span>
                                 </fmt-name>
                                 <p id="_">Level 3</p>
                                 <ol type="alphabet">
                                    <li id="_">
                                       <fmt-name id="_">
                                          <semx element="autonum" source="_">a</semx>
                                          <span class="fmt-label-delim">)</span>
                                       </fmt-name>
                                       <p id="_">Level 4</p>
                                    </li>
                                 </ol>
                              </li>
                           </ol>
                        </li>
                     </ol>
                  </li>
               </ol>
            </foreword>
         </preface>
      </iso-standard>
    INPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert.new({})
      .convert("test", input, true)
    expect(strip_guid(pres_output
      .sub(%r{<metanorma-extension>.*</metanorma-extension>}m, "")))
      .to be_xml_equivalent_to presxml
  end

  it "processes mixed ordered and unordered lists" do
    input = <<~INPUT
          <iso-standard xmlns="http://riboseinc.com/isoxml">
          <preface>
          <foreword id="_" displayorder="2">
        <ul id="A">
        <li id="A0a">
          <p id="_0091a277-fb0e-424a-aea8-f0001303fe78">Level 1</p>
          </li>
        <li id="A0b">
          <p id="_8a7b6299-db05-4ff8-9de7-ff019b9017b2">Level 1</p>
        <ol id="A1">
        <li id="A1a">
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 2</p>
        <ol id="A2">
        <li id="A2a">
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 3</p>
        <ol id="A3">
        <li id="A3a">
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 4</p>
        </li>
        </ol>
        </li>
        </ol>
        </li>
        </ol>
        </li>
        </ol>
      <ul id="B">
        <li id="B0a">
          <p id="_0091a277-fb0e-424a-aea8-f0001303fe78">Level 1</p>
          </li>
        <li id="B0b">
          <p id="_8a7b6299-db05-4ff8-9de7-ff019b9017b2">Level 1</p>
        <ol id="B1">
        <li id="B1a">
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 2</p>
        <ol id="B2">
        <li id="B2a">
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 3</p>
        <ol id="B3">
        <li id="B3a">
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 4</p>
        </li>
        </ol>
        </li>
        </ol>
        </li>
        </ol>
        </li>
        </ol>
      <ol id="C">
        <li id="C0a">
          <p id="_0091a277-fb0e-424a-aea8-f0001303fe78">Level 1</p>
          </li>
        <li id="C0b">
          <p id="_8a7b6299-db05-4ff8-9de7-ff019b9017b2">Level 1</p>
        <ol id="C1">
        <li id="C1a">
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 2</p>
        <ol id="C2">
        <li id="C2a">
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 3</p>
        <ol id="C3">
        <li id="C3a">
          <p id="_ea248b7f-839f-460f-a173-a58a830b2abe">Level 4</p>
        </li>
        </ol>
        </li>
        </ol>
        </li>
        </ol>
        </li>
        </ol>
      </foreword></preface>
      </iso-standard>
    INPUT
    presxml = <<~INPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
         <preface>
            <clause type="toc" id="_" displayorder="1">
               <fmt-title depth="1" id="_">Contents</fmt-title>
            </clause>
            <foreword id="_" displayorder="2">
               <title id="_">Foreword</title>
               <fmt-title depth="1" id="_">
                  <semx element="title" source="_">Foreword</semx>
               </fmt-title>
               <ul id="A">
                  <li id="A0a">
                     <fmt-name id="_">
                        <semx element="autonum" source="A0a">—</semx>
                     </fmt-name>
                     <p id="_">Level 1</p>
                  </li>
                  <li id="A0b">
                     <fmt-name id="_">
                        <semx element="autonum" source="A0b">—</semx>
                     </fmt-name>
                     <p id="_">Level 1</p>
                     <ol id="A1" type="arabic">
                        <li id="A1a">
                           <fmt-name id="_">
                              <semx element="autonum" source="A1a">1</semx>
                              <span class="fmt-label-delim">)</span>
                           </fmt-name>
                           <p id="_">Level 2</p>
                           <ol type="roman" id="A2">
                              <li id="A2a">
                                 <fmt-name id="_">
                                    <semx element="autonum" source="A2a">i</semx>
                                    <span class="fmt-label-delim">)</span>
                                 </fmt-name>
                                 <p id="_">Level 3</p>
                                 <ol id="A3" type="alphabet">
                                    <li id="A3a">
                                       <fmt-name id="_">
                                          <semx element="autonum" source="A3a">a</semx>
                                          <span class="fmt-label-delim">)</span>
                                       </fmt-name>
                                       <p id="_">Level 4</p>
                                    </li>
                                 </ol>
                              </li>
                           </ol>
                        </li>
                     </ol>
                  </li>
               </ul>
               <ul id="B">
                  <li id="B0a">
                     <fmt-name id="_">
                        <semx element="autonum" source="B0a">—</semx>
                     </fmt-name>
                     <p id="_">Level 1</p>
                  </li>
                  <li id="B0b">
                     <fmt-name id="_">
                        <semx element="autonum" source="B0b">—</semx>
                     </fmt-name>
                     <p id="_">Level 1</p>
                     <ol id="B1" type="arabic">
                        <li id="B1a">
                           <fmt-name id="_">
                              <semx element="autonum" source="B1a">1</semx>
                              <span class="fmt-label-delim">)</span>
                           </fmt-name>
                           <p id="_">Level 2</p>
                           <ol id="B2" type="roman">
                              <li id="B2a">
                                 <fmt-name id="_">
                                    <semx element="autonum" source="B2a">i</semx>
                                    <span class="fmt-label-delim">)</span>
                                 </fmt-name>
                                 <p id="_">Level 3</p>
                                 <ol id="B3" type="alphabet">
                                    <li id="B3a">
                                       <fmt-name id="_">
                                          <semx element="autonum" source="B3a">a</semx>
                                          <span class="fmt-label-delim">)</span>
                                       </fmt-name>
                                       <p id="_">Level 4</p>
                                    </li>
                                 </ol>
                              </li>
                           </ol>
                        </li>
                     </ol>
                  </li>
               </ul>
               <ol id="C" type="alphabet">
                  <li id="C0a">
                     <fmt-name id="_">
                        <semx element="autonum" source="C0a">a</semx>
                        <span class="fmt-label-delim">)</span>
                     </fmt-name>
                     <p id="_">Level 1</p>
                  </li>
                  <li id="C0b">
                     <fmt-name id="_">
                        <semx element="autonum" source="C0b">b</semx>
                        <span class="fmt-label-delim">)</span>
                     </fmt-name>
                     <p id="_">Level 1</p>
                     <ol id="C1" type="arabic">
                        <li id="C1a">
                           <fmt-name id="_">
                              <semx element="autonum" source="C1a">1</semx>
                              <span class="fmt-label-delim">)</span>
                           </fmt-name>
                           <p id="_">Level 2</p>
                           <ol id="C2" type="roman">
                              <li id="C2a">
                                 <fmt-name id="_">
                                    <semx element="autonum" source="C2a">i</semx>
                                    <span class="fmt-label-delim">)</span>
                                 </fmt-name>
                                 <p id="_">Level 3</p>
                                 <ol id="C3" type="alphabet">
                                    <li id="C3a">
                                       <fmt-name id="_">
                                          <semx element="autonum" source="C3a">a</semx>
                                          <span class="fmt-label-delim">)</span>
                                       </fmt-name>
                                       <p id="_">Level 4</p>
                                    </li>
                                 </ol>
                              </li>
                           </ol>
                        </li>
                     </ol>
                  </li>
               </ol>
            </foreword>
         </preface>
      </iso-standard>
    INPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert.new({})
      .convert("test", input, true)
    expect(strip_guid(pres_output
      .sub(%r{<metanorma-extension>.*</metanorma-extension>}m, "")))
      .to be_xml_equivalent_to presxml
  end

  it "processes lists" do
    input = <<~INPUT
        <iso-standard xmlns="http://riboseinc.com/isoxml">
        <bibdata><ext><doctype>standard</doctype></bibdata>
                <sections>
      <clause id="A" displayorder="1"><p>
      <ol type="alphabet" id="B">
      <li><p>A</p></li>
      <li><p>B</p></li>
      <li><ol type="arabic" id="C">
      <li>C</li>
      <li>D</li>
      <li><ol type="roman" id="D">
      <li>E</li>
      <li>F</li>
      <li><ol type="alphabet" id="E">
      <li>G</li>
      <li>H</li>
      <li><ol type="arabic" id="F">
      <li>I</li>
      <li>J</li>
      <li><ol type="roman" id="G">
      <li>K</li>
      <li>L</li>
      <li>M</li>
      </ol></li>
      <li>N</li>
      </ol></li>
      <li>O</li>
      </ol></li>
      <li>P</li>
      </ol></li>
      <li>Q</li>
      </ol></li>
      <li>R</li>
      </ol>
      <ul id="B1">
      <li><p>A</p></li>
      <li><p>B</p></li>
      <li><p>B1</p><ul id="C1">
      <li>C</li>
      <li>D</li>
      <li><ul id="D1">
      <li>E</li>
      <li>F</li>
      </ul></li>
      <li>Q</li>
      </ul></li>
      <li>R</li>
      </ul>
      </p></clause>
      </sections>
            </iso-standard>
    INPUT
    presxml = <<~OUTPUT
      <iso-standard xmlns="http://riboseinc.com/isoxml" type="presentation">
          <bibdata>
             <ext>
                <doctype>standard</doctype>
             </ext>
             <preface>
                <clause type="toc" id="_" displayorder="1">
                   <fmt-title depth="1" id="_">Contents</fmt-title>
                </clause>
             </preface>
             <sections>
                <clause id="A" displayorder="2">
                   <fmt-title depth="1" id="_">
                      <span class="fmt-caption-label">
                         <semx element="autonum" source="A">1</semx>
                         <span class="fmt-clause-delim">.</span>
                      </span>
                   </fmt-title>
                   <fmt-xref-label>
                      <span class="fmt-element-name">Clause</span>
                      <semx element="autonum" source="A">1</semx>
                   </fmt-xref-label>
                   <p>
                      <ol type="alphabet" id="B">
                         <li id="_">
                            <fmt-name id="_">
                               <semx element="autonum" source="_">a</semx>
                               <span class="fmt-label-delim">)</span>
                            </fmt-name>
                            <p>A</p>
                         </li>
                         <li id="_">
                            <fmt-name id="_">
                               <semx element="autonum" source="_">b</semx>
                               <span class="fmt-label-delim">)</span>
                            </fmt-name>
                            <p>B</p>
                         </li>
                         <li id="_">
                            <fmt-name id="_">
                               <semx element="autonum" source="_">c</semx>
                               <span class="fmt-label-delim">)</span>
                            </fmt-name>
                            <ol type="arabic" id="C">
                               <li id="_">
                                  <fmt-name id="_">
                                     <semx element="autonum" source="_">1</semx>
                                     <span class="fmt-label-delim">)</span>
                                  </fmt-name>
                                  C
                               </li>
                               <li id="_">
                                  <fmt-name id="_">
                                     <semx element="autonum" source="_">2</semx>
                                     <span class="fmt-label-delim">)</span>
                                  </fmt-name>
                                  D
                               </li>
                               <li id="_">
                                  <fmt-name id="_">
                                     <semx element="autonum" source="_">3</semx>
                                     <span class="fmt-label-delim">)</span>
                                  </fmt-name>
                                  <ol type="roman" id="D">
                                     <li id="_">
                                        <fmt-name id="_">
                                           <semx element="autonum" source="_">i</semx>
                                           <span class="fmt-label-delim">)</span>
                                        </fmt-name>
                                        E
                                     </li>
                                     <li id="_">
                                        <fmt-name id="_">
                                           <semx element="autonum" source="_">ii</semx>
                                           <span class="fmt-label-delim">)</span>
                                        </fmt-name>
                                        F
                                     </li>
                                     <li id="_">
                                        <fmt-name id="_">
                                           <semx element="autonum" source="_">iii</semx>
                                           <span class="fmt-label-delim">)</span>
                                        </fmt-name>
                                        <ol type="alphabet" id="E">
                                           <li id="_">
                                              <fmt-name id="_">
                                                 <semx element="autonum" source="_">a</semx>
                                                 <span class="fmt-label-delim">)</span>
                                              </fmt-name>
                                              G
                                           </li>
                                           <li id="_">
                                              <fmt-name id="_">
                                                 <semx element="autonum" source="_">b</semx>
                                                 <span class="fmt-label-delim">)</span>
                                              </fmt-name>
                                              H
                                           </li>
                                           <li id="_">
                                              <fmt-name id="_">
                                                 <semx element="autonum" source="_">c</semx>
                                                 <span class="fmt-label-delim">)</span>
                                              </fmt-name>
                                              <ol type="arabic" id="F">
                                                 <li id="_">
                                                    <fmt-name id="_">
                                                       <semx element="autonum" source="_">1</semx>
                                                       <span class="fmt-label-delim">)</span>
                                                    </fmt-name>
                                                    I
                                                 </li>
                                                 <li id="_">
                                                    <fmt-name id="_">
                                                       <semx element="autonum" source="_">2</semx>
                                                       <span class="fmt-label-delim">)</span>
                                                    </fmt-name>
                                                    J
                                                 </li>
                                                 <li id="_">
                                                    <fmt-name id="_">
                                                       <semx element="autonum" source="_">3</semx>
                                                       <span class="fmt-label-delim">)</span>
                                                    </fmt-name>
                                                    <ol type="roman" id="G">
                                                       <li id="_">
                                                          <fmt-name id="_">
                                                             <semx element="autonum" source="_">i</semx>
                                                             <span class="fmt-label-delim">)</span>
                                                          </fmt-name>
                                                          K
                                                       </li>
                                                       <li id="_">
                                                          <fmt-name id="_">
                                                             <semx element="autonum" source="_">ii</semx>
                                                             <span class="fmt-label-delim">)</span>
                                                          </fmt-name>
                                                          L
                                                       </li>
                                                       <li id="_">
                                                          <fmt-name id="_">
                                                             <semx element="autonum" source="_">iii</semx>
                                                             <span class="fmt-label-delim">)</span>
                                                          </fmt-name>
                                                          M
                                                       </li>
                                                    </ol>
                                                 </li>
                                                 <li id="_">
                                                    <fmt-name id="_">
                                                       <semx element="autonum" source="_">4</semx>
                                                       <span class="fmt-label-delim">)</span>
                                                    </fmt-name>
                                                    N
                                                 </li>
                                              </ol>
                                           </li>
                                           <li id="_">
                                              <fmt-name id="_">
                                                 <semx element="autonum" source="_">d</semx>
                                                 <span class="fmt-label-delim">)</span>
                                              </fmt-name>
                                              O
                                           </li>
                                        </ol>
                                     </li>
                                     <li id="_">
                                        <fmt-name id="_">
                                           <semx element="autonum" source="_">iv</semx>
                                           <span class="fmt-label-delim">)</span>
                                        </fmt-name>
                                        P
                                     </li>
                                  </ol>
                               </li>
                               <li id="_">
                                  <fmt-name id="_">
                                     <semx element="autonum" source="_">4</semx>
                                     <span class="fmt-label-delim">)</span>
                                  </fmt-name>
                                  Q
                               </li>
                            </ol>
                         </li>
                         <li id="_">
                            <fmt-name id="_">
                               <semx element="autonum" source="_">d</semx>
                               <span class="fmt-label-delim">)</span>
                            </fmt-name>
                            R
                         </li>
                      </ol>
                      <ul id="B1">
                         <li id="_">
                            <fmt-name id="_">
                               <semx element="autonum" source="_">—</semx>
                            </fmt-name>
                            <p>A</p>
                         </li>
                         <li id="_">
                            <fmt-name id="_">
                               <semx element="autonum" source="_">—</semx>
                            </fmt-name>
                            <p>B</p>
                         </li>
                         <li id="_">
                            <fmt-name id="_">
                               <semx element="autonum" source="_">—</semx>
                            </fmt-name>
                            <p>B1</p>
                            <ul id="C1">
                               <li id="_">
                                  <fmt-name id="_">
                                     <semx element="autonum" source="_">—</semx>
                                  </fmt-name>
                                  C
                               </li>
                               <li id="_">
                                  <fmt-name id="_">
                                     <semx element="autonum" source="_">—</semx>
                                  </fmt-name>
                                  D
                               </li>
                               <li id="_">
                                  <fmt-name id="_">
                                     <semx element="autonum" source="_">—</semx>
                                  </fmt-name>
                                  <ul id="D1">
                                     <li id="_">
                                        <fmt-name id="_">
                                           <semx element="autonum" source="_">—</semx>
                                        </fmt-name>
                                        E
                                     </li>
                                     <li id="_">
                                        <fmt-name id="_">
                                           <semx element="autonum" source="_">—</semx>
                                        </fmt-name>
                                        F
                                     </li>
                                  </ul>
                               </li>
                               <li id="_">
                                  <fmt-name id="_">
                                     <semx element="autonum" source="_">—</semx>
                                  </fmt-name>
                                  Q
                               </li>
                            </ul>
                         </li>
                         <li id="_">
                            <fmt-name id="_">
                               <semx element="autonum" source="_">—</semx>
                            </fmt-name>
                            R
                         </li>
                      </ul>
                   </p>
                </clause>
             </sections>
          </bibdata>
       </iso-standard>
    OUTPUT
    pres_output = Metanorma::Ieee::Presentation::XMLConvert.new(presxml_options)
      .convert("test", input, true)
    expect(strip_guid(pres_output
      .sub(%r{<localized-strings>.*</localized-strings>}m, "")))
      .to be_xml_equivalent_to presxml
  end
end
