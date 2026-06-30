# frozen_string_literal: true

module ActionEditor
  module Serializer
    # Serializes a Document to plain text (for search indexing, preview, etc.)
    class TextSerializer < Base
      # @param document [ActionEditor::Document]
      # @return [String]
      def serialize(document)
        document.blocks.filter_map { |block| serialize_block(block).presence }.join("\n\n")
      end

      # @param block [ActionEditor::Block::Base]
      # @return [String]
      def serialize_block(block)
        block.search_text
      end
    end
  end
end
