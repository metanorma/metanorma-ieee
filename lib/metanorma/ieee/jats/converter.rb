# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      # File-level adapter for the IEEE JATS transformer: converts a
      # presentation XML path (or XML string) and writes the output.
      class Converter
        def initialize(_options = {}); end

        # rubocop:disable-next Style/OptionalBooleanParameter
        def convert(in_fname, file = nil, _debug = false, out_fname = nil)
          input = file || File.read(in_fname, encoding: "utf-8")
          output = Jats.convert(input)
          File.write(out_fname, output, encoding: "utf-8") if out_fname
          output
        end
      end
    end
  end
end
