source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}" }

gemspec

gem "kaleidl", "~> 0.1"
# TEMPORARY, remove before merge: the DOCX output needs
# metanorma/metanorma#1976 and metanorma/metanorma-iso#2120, neither of which
# is released yet.
gem "metanorma", github: "metanorma/metanorma",
                 branch: "fix/fmt-definition-paragraphs"
gem "metanorma-iso", github: "metanorma/metanorma-iso",
                     branch: "fix/docx-semx-preferred-and-preface"
gem "metanorma-plugin-lutaml", github: "metanorma/metanorma-plugin-lutaml", branch: "main"

group :development, :test do
  gem "canon"
  gem "debug"
  gem "openssl"
  gem "rake", "~> 13.0"
  gem "rspec", "~> 3.6"
  gem "rubocop", "~> 1"
  gem "rubocop-performance"
  gem "sassc-embedded", "~> 1"
  gem "simplecov", "~> 0.15"
end

group :development, :test do
  gem "rubocop-rake"
  gem "rubocop-rspec"
end

eval_gemfile("Gemfile.devel") rescue nil
