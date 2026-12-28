# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Read-only view over the IEEE document-model root, bound to the
        # IEEE STS profile (reader class + term classes).
        class SourceDocument <
          Metanorma::Document::Sts::Transformer::SourceDocument
          def self.parse(input, profile: Metanorma::Ieee::Sts::Profile.instance)
            super
          end

          def self.from_xml(input,
                            profile: Metanorma::Ieee::Sts::Profile.instance)
            parse(input, profile: profile)
          end

          def initialize(typed_root,
                         profile: Metanorma::Ieee::Sts::Profile.instance)
            super
          end
        end
      end
    end
  end
end
