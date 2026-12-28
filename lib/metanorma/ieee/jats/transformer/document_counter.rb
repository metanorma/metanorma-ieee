# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Counts block elements in the typed document for the JATS
        # `<counts>` block.
        class DocumentCounter < Base
          WATCHED = {
            "FigureBlock" => :fig,
            "TableBlock" => :table,
          }.freeze

          def count(source)
            @counts = Hash.new(0)
            @visited = {}.compare_by_identity
            roots(source).each { |node| walk(node) }
            @counts
          end

          private

          def roots(source)
            [source.preface, source.sections, source.bibliography,
             source.annexes, source.boilerplate].compact
          end

          def walk(node)
            return if node.nil?

            if node.is_a?(Array)
              node.each { |item| walk(item) }
              return
            end
            walk_model(node)
          end

          def walk_model(node)
            return unless node.is_a?(Lutaml::Model::Serializable)
            return if @visited.key?(node)

            @visited[node] = true
            record(node)
            node.each_mixed_content { |child| walk(child) }
          end

          def record(node)
            kind = WATCHED[node.class.name.split("::").last]
            @counts[kind] += 1 if kind
          end
        end
      end
    end
  end
end
