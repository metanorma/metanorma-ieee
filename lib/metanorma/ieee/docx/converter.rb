# frozen_string_literal: true

module Metanorma
  module Ieee
    module Docx
      # IEEE Word output, for both :doc and :docx: the IEEE DOCX adapter
      # behind the converter call shape that the processor and the
      # Asciidoctor converter use, convert(input, file, debug, output).
      # :doc is another name for :docx, so the file written is always a
      # DOCX package with a .docx name.
      class Converter
        LEGACY_EXTENSIONS = [".doc", ".mht", ".mhtml"].freeze

        # The converter options are accepted for the common call shape; the
        # adapter takes its layout from the document itself.
        def initialize(_options = {}); end

        # Positional, as every IsoDoc converter's convert is called.
        def convert(input_filename, file = nil, _debug = false, # rubocop:disable Style/OptionalBooleanParameter
                    output_filename = nil)
          require_relative "adapter"
          output = self.class.docx_name(output_filename ||
                                        default_output(input_filename))
          Adapter.new.convert(xml(input_filename, file), output)
          output
        end

        def self.docx_name(filename)
          ext = File.extname(filename)
          return filename unless LEGACY_EXTENSIONS.include?(ext.downcase)

          "#{filename.delete_suffix(ext)}.docx"
        end

        private

        def xml(input_filename, file)
          file ||= File.read(input_filename, encoding: "utf-8")
          file.respond_to?(:to_xml) ? file.to_xml : file
        end

        def default_output(input_filename)
          "#{input_filename.sub(/(\.presentation)?\.xml\z/, '')}.docx"
        end
      end
    end
  end
end
