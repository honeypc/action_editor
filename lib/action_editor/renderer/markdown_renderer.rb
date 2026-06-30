# frozen_string_literal: true

module ActionEditor
  module Renderer
    # Renders documents and blocks to Markdown.
    class MarkdownRenderer < Base
      def render_document(document, **)
        Serializer::MarkdownSerializer.new.serialize(document)
      end

      def render_block(block, **)
        Serializer::MarkdownSerializer.new.serialize_block(block)
      end
    end
  end
end
