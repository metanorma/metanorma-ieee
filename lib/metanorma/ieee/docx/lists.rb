# frozen_string_literal: true

require_relative "numbering"

module Metanorma
  module Ieee
    module Docx
      # The numbering instances of the lists that start their own count:
      # each ordered list and each run of numbered notes. They are added to
      # word/numbering.xml of the saved DOCX.
      class Lists
        # Above the numIds of the template, one per stylesheet list.
        FIRST_ID = 100

        def initialize(numbering)
          @numbering = numbering
          @instances = []
        end

        # A new instance of stylesheet list +list+ whose level +depth+
        # starts at +start+, optionally with its own +format+ and label
        # +text+. Returns its numId.
        def add(list, depth: 1, start: 1, format: nil, text: nil)
          id = FIRST_ID + @instances.size
          @instances << { id: id, list: list,
                          override: override(list, depth, start, format, text) }
          id
        end

        # Uniword drops a paragraph's reference to a numbering instance it
        # does not know, so the document +model+ is told of them.
        def register(model)
          instances = model.numbering_configuration.instances
          @instances.each do |instance|
            instances << Uniword::Wordprocessingml::NumberingInstance
              .new(num_id: instance[:id], abstract_num_id: instance[:list])
          end
        end

        # Writes the instances' overrides into +xml+, numbering.xml.
        def apply(xml)
          @instances.each do |instance|
            path = "//w:num[@w:numId='#{instance[:id]}']"
            node = xml.at_xpath(path, "w" => Template::W)
            node&.replace(element(instance))
          end
        end

        def empty?
          @instances.empty?
        end

        private

        def element(instance)
          "<w:num w:numId=\"#{instance[:id]}\">" \
            "<w:abstractNumId w:val=\"#{instance[:list]}\"/>" \
            "#{instance[:override]}</w:num>"
        end

        def override(list, depth, start, format, text)
          level = if format || text
                    @numbering.level(list, depth, format: format, text: text)
                  end
          "<w:lvlOverride w:ilvl=\"#{depth - 1}\">" \
            "<w:startOverride w:val=\"#{start}\"/>#{level}</w:lvlOverride>"
        end
      end
    end
  end
end
