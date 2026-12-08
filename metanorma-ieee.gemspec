lib = File.expand_path("lib", __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require "metanorma/ieee/version"

Gem::Specification.new do |spec|
  spec.name          = "metanorma-ieee"
  spec.version       = Metanorma::Ieee::VERSION
  spec.authors       = ["Ribose Inc."]
  spec.email         = ["open.source@ribose.com"]

  spec.summary       = "Metanorma for the IEEE"
  spec.description   = <<~DESCRIPTION
    Metanorma for the ITU.
  DESCRIPTION

  spec.homepage      = "https://github.com/metanorma/metanorma-ieee"
  spec.license       = "BSD-2-Clause"

  spec.files         = `git ls-files -z`.split("\x0").reject do |f|
    f.match(%r{^(test|spec|features|bin|.github)/}) \
    || f.match(%r{Rakefile|bin/rspec})
  end
  spec.bindir        = "exe"
  spec.executables   = spec.files.grep(%r{^exe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]
  spec.required_ruby_version = Gem::Requirement.new(">= 3.3.0")

  spec.add_dependency "asciidoctor"
  spec.add_dependency "isoics"
  spec.add_dependency "lutaml-model", "~> 0.8.214", "!= 0.8.215"
  spec.add_dependency "metanorma-core", "~> 0.2.7"
  spec.add_dependency "metanorma-document", "~> 0.5.15"
  spec.add_dependency "metanorma-iso", ">= 3.5.4"
  spec.add_dependency "metanorma-standoc", "~> 3.5.48"
  spec.add_dependency "metanorma-utils"
  spec.add_dependency "mnconvert", "~> 1.20"
  spec.add_dependency "pubid", "~> 2.0.3"
  spec.add_dependency "relaton", "~> 3.1.30"

  spec.add_development_dependency "canon"
  spec.add_development_dependency "debug"
  spec.add_development_dependency "guard", "~> 2.14"
  spec.add_development_dependency "guard-rspec", "~> 4.7"
  spec.add_development_dependency "openssl"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.6"
  spec.add_development_dependency "rubocop", "~> 1"
  spec.add_development_dependency "rubocop-performance"
  spec.add_development_dependency "sassc-embedded", "~> 1"
  spec.add_development_dependency "simplecov", "~> 0.15"
  spec.add_development_dependency "timecop", "~> 0.9"
  spec.add_development_dependency "webmock"
end
