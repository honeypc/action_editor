# frozen_string_literal: true

module ActionEditor
  module Renderer
    # Renders documents and blocks to plain text.
    class TextRenderer < Base
      def render_document(document, **)
        Serializer::TextSerializer.new.serialize(document)
      end

      def render_block(block, **)
        block.search_text
      end
    end
  end
end
