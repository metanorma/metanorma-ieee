require "metanorma/ieee"
require "asciidoctor"
require "isodoc/ieee"
require "metanorma-core"

if defined? Metanorma::Registry
  Metanorma::Registry.instance.register(Metanorma::Ieee::Processor)
end
