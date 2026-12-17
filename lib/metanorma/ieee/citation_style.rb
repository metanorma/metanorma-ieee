require "relaton/render"

module Metanorma
  module Ieee
    #
    # The IEEE flavor's citation renderer: an extension of the
    # relaton-render General facade carrying this gem's CitationStyle
    # instance. Supersedes the 1.x stack this gem carried under
    # lib/relaton/render, which subclassed relaton-render 1.x internals
    # that the 3.0.0.pre engine no longer ships.
    #
    class CitationStyle < ::Relaton::Render::General
      STYLE_PATH = File.join(__dir__, "ieee-style.yml")

      # The IEEE presentation-of-models rules are engine-registered
      # (ieee_identifier, ieee_component_part, ieee_access,
      # ieee_medium) and selected as pack data in ieee-style.yml; this
      # facade carries only the home-standard resolution

      # 1.x use_terminator?: home standards carry no bibliography
      # terminator
      def terminate_reference(ref, item = nil)
        return ref if item && IeeeElements.home_publisher?(item)

        super
      end

      def initialize(options = {})
        super
        options = deep_symbolize(options)
        @renderer_opts[:style] = options[:style] || STYLE_PATH
        @renderer = IeeeElements::IeeeRenderer.new(**@renderer_opts)
      end

      # A collection's items may each declare their own language: the
      # per-language renderer carries the style and home-docid test too
      def renderer_for(lang)
        return @renderer if lang.nil? || lang == @lang

        @renderers_by_lang[lang] ||= IeeeElements::IeeeRenderer.new(
          **@renderer_opts,
          lang: lang,
          script: %w(ja ko zh).include?(lang) ? nil : "Latn",
        )
      end
    end
  end
end
