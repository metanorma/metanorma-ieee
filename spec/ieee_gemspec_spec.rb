# frozen_string_literal: true

require "rubygems"

RSpec.describe "metanorma-ieee gemspec" do
  # The IEEE renderer descends from the shared StandardRenderer, but the
  # document model still subclasses the ISO document model
  # (Metanorma::IsoDocument alias) until that model moves to
  # metanorma-document.
  it "declares metanorma-iso as a runtime dependency" do
    spec = Gem::Specification.load(File.expand_path("../metanorma-ieee.gemspec", __dir__))

    expect(spec.runtime_dependencies.map(&:name)).to include("metanorma-iso")
  end
end
