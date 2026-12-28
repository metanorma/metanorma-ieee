# frozen_string_literal: true

module Metanorma
  module Ieee
    module Jats
      module Transformer
        # Walks paragraph mixed content and returns [kind, value] entries,
        # then appends them onto a Niso::Jats target model.
        class InlineTransformer < Base
          SIMPLE_INLINES = {
            "StrongRawElement" => :bold,
            "StrongElement" => :bold,
            "EmRawElement" => :italic,
            "EmElement" => :italic,
            "TtElement" => :monospace,
            "SubElement" => :sub,
            "SupElement" => :sup,
          }.freeze

          INLINE_HANDLERS = {
            "XrefElement" => :xref_entry,
            "FmtXrefElement" => :xref_entry,
            "LinkElement" => :link_entry,
            "FmtLinkElement" => :link_entry,
            "FmtErefElement" => :link_entry,
            "ErefElement" => :eref_entry,
            "FnElement" => :fn_entry,
            "BrElement" => :space_entry,
            "TabElement" => :space_entry,
            "Image" => :ignore_entry,
            "InlineGraphic" => :ignore_entry,
            "StemInlineElement" => :stem_entry,
            "FmtStemElement" => :stem_entry,
            "AsciimathElement" => :stem_entry,
            "MathElement" => :stem_entry,
          }.freeze

          def entries_for(source)
            entries = []
            walk(source, entries)
            merge_text(entries)
          end

          def apply(entries, target)
            entries.each do |kind, value|
              if kind == :text
                ModelBuilder.inline_text(target, value)
              else
                append_entry(target, kind, value)
              end
            end
            target
          end

          def append_entry(target, kind, value)
            if target.class.attributes.key?(kind)
              target.public_send(kind, value)
            elsif target.class.attributes.key?(:content)
              target.content(value.to_s)
            end
          end

          # ---- special inline handlers (public extension points) ------

          def xref_entry(node, entries)
            entries << [:xref, xref_model(node)]
          end

          def link_entry(node, entries)
            append_optional(entries, :ext_link, link_model(node))
          end

          def eref_entry(node, entries)
            append_optional(entries, :ext_link, eref_model(node))
          end

          def fn_entry(node, entries)
            append_optional(entries, :fn, fn_model(node))
          end

          def space_entry(_node, entries)
            entries << [:text, " "]
          end

          def ignore_entry(_node, _entries); end

          def stem_entry(node, entries)
            stem = stem_text(node)
            entries << [:text, stem] unless stem.empty?
          end

          private

          def walk(node, entries)
            return if node.nil?

            case node
            when String then entries << [:text, node]
            when Numeric then entries << [:text, node.to_s]
            when Lutaml::Model::Serializable then walk_model(node, entries)
            end
          end

          def walk_model(node, entries)
            name = node.class.name.split("::").last
            kind = SIMPLE_INLINES[name]
            return simple_entry(node, entries, kind) if kind

            handler = INLINE_HANDLERS[name]
            return public_send(handler, node, entries) if handler

            walk_children(node, entries)
          end

          def simple_entry(node, entries, kind)
            entries << [kind, ModelBuilder.public_send(kind, text(node))]
          end

          def walk_children(node, entries)
            before = entries.length
            node.each_mixed_content { |child| walk(child, entries) }
            return if entries.length > before

            value = RenderedTextExtractor.text_of(node)
            entries << [:text, value] unless value.empty?
          end

          def append_optional(entries, kind, value)
            entries << [kind, value] if value
          end

          def text(node)
            RenderedTextExtractor.text_of(node)
          end

          def xref_model(node)
            rid = target_of(node)
            label = text(node)
            label = rid.to_s if label.empty?
            ModelBuilder.xref(rid: rid, text: label)
          end

          def link_model(node)
            target = target_of(node)
            label = text(node)
            return nil if label.empty? && target.nil?

            ModelBuilder.ext_link(href: target, content: label)
          end

          def eref_model(node)
            label = node.citeas.to_s
            label = text(node) if label.empty?
            return nil if label.empty?

            ModelBuilder.ext_link(href: nil, content: label)
          end

          def fn_model(node)
            id = id_of(node)
            paras = Array(node.p).map do |para|
              paragraph_transformer.transform(para)
            end
            return nil if paras.empty?

            ModelBuilder.fn(id: id, paragraphs: paras)
          end

          def stem_text(node)
            has_ascii = node.class.attributes.key?(:asciimath)
            raw = has_ascii ? Array(node.asciimath) : []
            text = raw.map { |a| RenderedTextExtractor.text_of(a) }.join
            text = RenderedTextExtractor.text_of(node) if text.empty?
            text
          end

          def target_of(node)
            node.class.attributes.key?(:target) ? node.target : nil
          end

          def id_of(node)
            node.class.attributes.key?(:id) ? node.id : nil
          end

          def merge_text(entries)
            entries.each_with_object([]) do |(kind, value), merged|
              if kind == :text
                append_text_run(merged, value)
              else
                merged << [kind, value]
              end
            end
          end

          def append_text_run(merged, value)
            str = value.to_s.gsub(/\s+/, " ")
            return if str.empty?

            if merged.last && merged.last[0] == :text
              merged.last[1] += str
            else
              merged << [:text, str]
            end
          end
        end
      end
    end
  end
end
