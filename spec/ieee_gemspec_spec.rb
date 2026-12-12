# frozen_string_literal: true

require "rubygems"

RSpec.describe "metanorma-ieee gemspec" do
  # The IEEE document model subclasses the shared IsoDocument model of
  # metanorma-document and the renderer descends from the shared
  # StandardRenderer; the ISO flavor is not a dependency of this one.
  it "does not declare metanorma-iso as a runtime dependency" do
    spec = Gem::Specification.load(File.expand_path("../metanorma-ieee.gemspec", __dir__))

    expect(spec.runtime_dependencies.map(&:name)).not_to include("metanorma-iso")
  end
end
