# frozen_string_literal: true

require "rubygems"
require "open3"

RSpec.describe "metanorma-ieee gemspec" do
  let(:root) { File.expand_path("..", __dir__) }
  let(:generated_output) { /\A(?:test\.|\.asciidoc\.log\.txt\z)/ }

  it "does not track generated spec outputs" do
    files, status = Open3.capture2("git", "ls-files", "-z", chdir: root)

    expect(status.success?).to be(true)
    expect(files.split("\0").grep(generated_output)).to be_empty
  end

  it "does not package generated spec outputs" do
    spec = Dir.chdir(root) do
      Gem::Specification.load(File.join(root, "metanorma-ieee.gemspec"))
    end

    expect(spec.files.grep(generated_output)).to be_empty
  end

  # metanorma/ieee/document requires metanorma/iso/document and subclasses
  # the ISO document model; without the dependency the JSON output of
  # metanorma-cli#518 fails to load the IEEE model.
  it "declares metanorma-iso as a runtime dependency" do
    spec = Gem::Specification.load(File.expand_path("../metanorma-ieee.gemspec", __dir__))

    expect(spec.runtime_dependencies.map(&:name)).to include("metanorma-iso")
  end
end
