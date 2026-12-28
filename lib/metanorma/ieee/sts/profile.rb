# frozen_string_literal: true

require "metanorma/document"
require "metanorma/ieee/document"

module Metanorma
  module Ieee
    module Sts
      # The IEEE publisher profile for the shared STS engine
      # (Metanorma::Document::Sts). Supplies the IEEE document-model
      # reader, the IEEE-2.0 DTD version, and the structure-hook
      # overrides that emit Sts::IeeeSts models.
      class Profile
        def self.instance
          @instance ||= build_profile.freeze.tap do |profile|
            Metanorma::Document::Sts::Profiles.register(profile)
          end
        end

        def self.build_profile
          Metanorma::Document::Sts::Profile.new(
            name: :ieee,
            org_abbrev: "IEEE",
            dtd_version: "IEEE-2.0",
            reader_class: Metanorma::Ieee::Document::Root,
            identity: identity,
            class_overrides: overrides,
          )
        end

        def self.identity
          Metanorma::Document::Sts::Profile::Identity.new(
            publisher_name: "IEEE",
            publisher_address: "",
            version_string: "",
          )
        end

        # Built lazily: the IEEE subclasses load through the
        # Sts::Transformer autoloads after this file.
        def self.overrides
          engine = Metanorma::Document::Sts::Transformer
          ieee = Metanorma::Ieee::Sts::Transformer
          %i[Context DocumentTransformer FrontTransformer BodyTransformer
             BackTransformer BlockDispatcher SectionTransformer
             ReferenceTransformer FormulaTransformer Standard].to_h do |name|
            [engine.const_get(name), ieee.const_get(name)]
          end
        end
      end
    end
  end
end
