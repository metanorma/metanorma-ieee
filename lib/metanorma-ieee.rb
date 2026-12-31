require "metanorma/ieee"
require "asciidoctor"
require "metanorma/ieee/presentation"
require "metanorma-core"

if defined? Metanorma::Registry
  Metanorma::Registry.instance.register(Metanorma::Ieee::Processor)
end
