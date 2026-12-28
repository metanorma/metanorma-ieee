# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Builds Niso::Jats::List from UnorderedList / OrderedList nodes.
        class ListTransformer < Base
          ORDERED_LIST =
            Metanorma::Document::Components::Lists::OrderedList

          def transform(source_list)
            list_type = list_type_for(source_list)
            items = Array(source_list.listitem).map do |item|
              transform_item(item)
            end
            ModelBuilder.list(list_type: list_type, items: items)
          end

          private

          def list_type_for(source_list)
            source_list.is_a?(ORDERED_LIST) ? "ordered" : "bullet"
          end

          def transform_item(item)
            paragraphs = Array(item.paragraphs).map do |para|
              paragraph_transformer.transform(para)
            end
            nested = nested_lists(item)
            ModelBuilder.list_item(paragraphs: paragraphs, lists: nested)
          end

          def nested_lists(item)
            %i[unordered_lists ordered_lists].flat_map do |attr|
              next [] unless item.class.attributes.key?(attr)

              Array(item.public_send(attr)).map { |list| transform(list) }
            end
          end
        end
      end
    end
  end
end
