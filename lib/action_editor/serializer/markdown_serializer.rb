# frozen_string_literal: true

module ActionEditor
  module Serializer
    # Serializes a Document to Markdown.
    class MarkdownSerializer < Base
      # @param document [ActionEditor::Document]
      # @return [String]
      def serialize(document)
        document.blocks.map { |block| serialize_block(block) }.join("\n\n")
      end

      # @param block [ActionEditor::Block::Base]
      # @return [String]
      def serialize_block(block)
        method_name = :"render_#{block.class.block_type}"
        respond_to?(method_name, true) ? send(method_name, block) : ''
      end

      private

      def render_paragraph(block)
        block.content&.to_plain_text.to_s
      end

      def render_heading(block)
        level = block.level&.sub('h', '').to_i
        hashes = '#' * [level, 1].max
        "#{hashes} #{block.text}"
      end

      def render_quote(block)
        lines = block.content&.to_plain_text.to_s.split("\n").map { |l| "> #{l}" }
        result = lines.join("\n")
        result += "\n>\n> — #{block.citation}" if block.citation.present?
        result
      end

      def render_image(block)
        img = block.image || {}
        alt = block.alt || img['alt'] || ''
        "![#{alt}](#{img['url']})"
      end

      def render_code(block)
        lang = block.language || ''
        "```#{lang}\n#{block.code}\n```"
      end

      def render_button(block)
        "[#{block.text}](#{block.url})"
      end

      def render_divider(_block)
        '---'
      end

      def render_html(block)
        block.html.to_s
      end

      def render_markdown(block)
        block.content.to_s
      end

      def render_heading_text(block)
        block.text.to_s
      end
    end
  end
end
