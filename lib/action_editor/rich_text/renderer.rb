# frozen_string_literal: true

module ActionEditor
  module RichText
    # Converts a ProseMirror-compatible JSON document to HTML, Markdown, or plain text.
    class Renderer
      # @param document [Hash] ProseMirror doc node
      # @return [String] HTML
      def to_html(document)
        render_node(document, :html)
      end

      # @param document [Hash] ProseMirror doc node
      # @return [String] plain text
      def to_plain_text(document)
        render_node(document, :text)
      end

      # @param document [Hash] ProseMirror doc node
      # @return [String] Markdown
      def to_markdown(document)
        render_node(document, :markdown)
      end

      private

      def render_node(node, format)
        return '' if node.nil?

        type     = node['type'].to_s
        children = Array(node['content'])
        text     = node['text'].to_s
        attrs    = node['attrs'] || {}

        case type
        when 'doc'
          children.map { |c| render_node(c, format) }.join(format == :html ? "\n" : "\n\n")

        when 'paragraph'
          inner = children.map { |c| render_node(c, format) }.join
          case format
          when :html     then "<p>#{inner}</p>"
          when :text     then "#{inner}\n"
          when :markdown then "\n#{inner}\n"
          end

        when 'heading'
          inner = children.map { |c| render_node(c, format) }.join
          level = (attrs['level'] || 2).to_i
          case format
          when :html     then "<h#{level}>#{inner}</h#{level}>"
          when :text     then "#{inner}\n"
          when :markdown then "#{'#' * level} #{inner}"
          end

        when 'blockquote'
          inner = children.map { |c| render_node(c, format) }.join
          case format
          when :html     then "<blockquote>#{inner}</blockquote>"
          when :text     then inner.split("\n").map { |l| "> #{l}" }.join("\n")
          when :markdown then inner.split("\n").map { |l| "> #{l}" }.join("\n")
          end

        when 'bulletList', 'orderedList'
          tag   = type == 'orderedList' ? 'ol' : 'ul'
          inner = children.map { |c| render_node(c, format) }.join
          case format
          when :html     then "<#{tag}>#{inner}</#{tag}>"
          when :text     then inner
          when :markdown then inner
          end

        when 'listItem'
          inner = children.map { |c| render_node(c, format) }.join.strip
          case format
          when :html     then "<li>#{inner}</li>"
          when :text     then "• #{inner}\n"
          when :markdown then "- #{inner}"
          end

        when 'codeBlock'
          code = children.map { |c| render_node(c, :text) }.join
          lang = attrs['language'] || ''
          case format
          when :html     then "<pre><code class=\"language-#{lang}\">#{escape_html(code)}</code></pre>"
          when :text     then code
          when :markdown then "```#{lang}\n#{code}\n```"
          end

        when 'horizontalRule'
          case format
          when :html     then '<hr>'
          when :text     then "---\n"
          when :markdown then '---'
          end

        when 'hardBreak'
          case format
          when :html     then '<br>'
          when :text     then "\n"
          when :markdown then "  \n"
          end

        when 'text'
          marks  = Array(node['marks'])
          result = format == :html ? escape_html(text) : text
          apply_marks(result, marks, format)

        when 'image'
          src = attrs['src'].to_s
          alt = attrs['alt'].to_s
          case format
          when :html     then "<img src=\"#{escape_html(src)}\" alt=\"#{escape_html(alt)}\" loading=\"lazy\">"
          when :text     then ''
          when :markdown then "![#{alt}](#{src})"
          end

        when 'html'
          raw = node['html'].to_s
          case format
          when :html     then raw
          when :text     then raw.gsub(/<[^>]+>/, '').strip
          when :markdown then raw
          end

        else
          children.map { |c| render_node(c, format) }.join
        end
      end

      def apply_marks(text, marks, format)
        marks.reduce(text) do |result, mark|
          case mark['type']
          when 'bold'
            case format
            when :html     then "<strong>#{result}</strong>"
            when :markdown then "**#{result}**"
            else result
            end
          when 'italic'
            case format
            when :html     then "<em>#{result}</em>"
            when :markdown then "_#{result}_"
            else result
            end
          when 'code'
            case format
            when :html     then "<code>#{result}</code>"
            when :markdown then "`#{result}`"
            else result
            end
          when 'link'
            href = mark.dig('attrs', 'href').to_s
            case format
            when :html     then "<a href=\"#{escape_html(href)}\">#{result}</a>"
            when :markdown then "[#{result}](#{href})"
            else result
            end
          when 'strike'
            case format
            when :html     then "<s>#{result}</s>"
            when :markdown then "~~#{result}~~"
            else result
            end
          when 'underline'
            case format
            when :html then "<u>#{result}</u>"
            else result
            end
          else
            result
          end
        end
      end

      def escape_html(str)
        str.to_s
           .gsub('&', '&amp;')
           .gsub('<', '&lt;')
           .gsub('>', '&gt;')
           .gsub('"', '&quot;')
      end
    end
  end
end
