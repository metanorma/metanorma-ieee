# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Open/closed dispatch by typed model class name.
        class BlockDispatcher < Base
          DISPATCH = {
            "ParagraphBlock" => %i[paragraph_transformer transform],
            "UnorderedList" => %i[list_transformer transform],
            "OrderedList" => %i[list_transformer transform],
            "DefinitionList" => %i[dl_transformer transform],
            "TableBlock" => %i[table_transformer transform],
            "FigureBlock" => %i[figure_transformer transform],
            "FormulaBlock" => %i[formula_transformer transform],
            "SourcecodeBlock" => %i[note_transformer transform_sourcecode],
            "NoteBlock" => %i[note_transformer transform],
            "ExampleBlock" => %i[note_transformer transform_example],
            "AdmonitionBlock" => %i[note_transformer transform_admonition],
            "QuoteBlock" => %i[note_transformer transform_quote],
            "Term" => %i[term_transformer transform],
            "ClauseSection" => %i[section_transformer transform],
            "AnnexSection" => %i[section_transformer transform],
            "TermsSection" => %i[section_transformer transform],
            "ContentSection" => %i[section_transformer transform],
            "DefinitionSection" => %i[section_transformer transform],
            "StandardReferencesSection" => %i[section_transformer transform],
          }.freeze

          def dispatch(node)
            return nil if node.nil? || node.is_a?(String)
            return nil unless node.is_a?(Lutaml::Model::Serializable)

            entry = DISPATCH[node.class.name.split("::").last]
            return nil unless entry

            public_send(entry[0]).public_send(entry[1], node)
          end
        end
      end
    end
  end
end
