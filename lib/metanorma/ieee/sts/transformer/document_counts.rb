# frozen_string_literal: true

module Metanorma
  module Ieee
    module Sts
      module Transformer
        # Counts the blocks the IEEE STS <counts> element reports from the
        # transformed document: figures, tables and display formulas in
        # the body, and bibliography entries in the back ref-lists.
        class DocumentCounts
          def initialize(body:, back:)
            @body = body
            @back = back
          end

          def counts
            body = tally(@body)
            back = tally(@back)
            ModelBuilder.counts(
              fig_count: body[:fig],
              table_count: body[:table],
              equation_count: body[:formula],
              ref_count: back[:ref],
            )
          end

          private

          def tally(root)
            result = Hash.new(0)
            walk(root, {}.compare_by_identity, result)
            result
          end

          def walk(node, seen, result)
            return unless countable?(node) && !seen[node]

            seen[node] = true
            count_node(node, result)
            child_models(node).each { |child| walk(child, seen, result) }
          end

          def countable?(node)
            node.is_a?(Lutaml::Model::Serializable)
          end

          def child_models(node)
            node.class.attributes.keys.flat_map do |name|
              values = node.public_send(name)
              next [] if scalar?(values)

              values.is_a?(Array) ? values : [values]
            end
          end

          def scalar?(value)
            value.nil? || value.is_a?(String) || value.is_a?(Numeric)
          end

          def count_node(node, result)
            result[:fig] += 1 if node.is_a?(::Sts::IsoSts::Fig)
            result[:table] += 1 if node.is_a?(::Sts::TbxIsoTml::TableWrap)
            result[:formula] += 1 if node.is_a?(::Sts::IsoSts::DispFormula)
            result[:ref] += 1 if node.is_a?(::Sts::IsoSts::Ref)
          end
        end
      end
    end
  end
end
