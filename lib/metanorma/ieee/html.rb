# frozen_string_literal: true

require "metanorma/html"

module Metanorma
  module Ieee
    # HTML format slice for the flavor: the renderer, registered with
    # the harness from ieee/document.rb. Renders iso-style; the IEEE
    # root uses the IEEE sections plus shared standoc classes.
    module Html
      autoload :Cover, "#{__dir__}/html/cover"
      autoload :Renderer, "#{__dir__}/html/renderer"

      # The flavor's theme directory: theme.yaml under themes/ieee/.
      THEMES_DIR = File.expand_path("themes", __dir__).freeze
      THEME_DIR = File.join(THEMES_DIR, "ieee").freeze

      # The IEEE flavor owns its presentation theme: register it so
      # metanorma-document resolves Theme.load(:ieee) to this gem's copy
      # (metanorma-document#219: the engine carries no brand themes).
      Metanorma::Html::Theme.register_themes_dir(THEMES_DIR)
    end
  end
end
