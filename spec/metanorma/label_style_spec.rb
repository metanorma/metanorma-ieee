# frozen_string_literal: true

require "spec_helper"

require "kaleidl"

RSpec.describe "the IEEE LADL label-style profile" do
  it "loads and carries its style name" do
    path = File.expand_path("../../lib/metanorma/ieee/label_style.lml", __dir__)
    profile = Kaleidl.load_profile(path).to_h
    style = profile["instances"].find { |i| i["type"] == "LabelStyle" }
    expect(style["properties"]["name"]).to eq("Ieee Label Style")
  end

  it "numbers subfigures with the figure number and a hyphen" do
    path = File.expand_path("../../lib/metanorma/ieee/label_style.lml", __dir__)
    tree = {
      "id" => "doc", "type" => "document", "context" => "DocumentContext",
      "children" => [
        { "id" => "fig", "type" => "figure",
          "children" => [{ "id" => "sub1", "type" => "subfigure", "children" => [] },
                         { "id" => "sub2", "type" => "subfigure", "children" => [] }] },
      ],
    }
    labels = Kaleidl::Engine.new(Kaleidl.load_profile(path)).label(tree)
      .labels_by_element_id

    expect(%w[sub1 sub2].map { |id| labels[id].value })
      .to eq(["Figure 1-1", "Figure 1-2"])
  end
end
