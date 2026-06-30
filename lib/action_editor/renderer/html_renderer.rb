# frozen_string_literal: true

module ActionEditor
  module Renderer
    # Renders documents and blocks to HTML without a Rails view context.
    # Uses the Serializer::HtmlSerializer under the hood.
    class HtmlRenderer < Base
      # @param document [ActionEditor::Document]
      # @return [String]
      def render_document(document, **)
        Serializer::HtmlSerializer.new.serialize(document)
      end

      # @param block  [ActionEditor::Block::Base]
      # @return [String]
      def render_block(block, **)
        Serializer::HtmlSerializer.new.serialize_block(block)
      end
    end
  end
end
