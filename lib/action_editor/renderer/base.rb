# frozen_string_literal: true

module ActionEditor
  module Renderer
    # Abstract base class for all renderers.
    #
    # A renderer converts a Document or Block to a target format (HTML, Markdown, JSON, etc.)
    # Subclasses must implement `render_document` and optionally `render_block`.
    class Base
      # Render a full document.
      #
      # @param document [ActionEditor::Document]
      # @param options  [Hash]
      # @return [String]
      def render_document(document, **options)
        raise NotImplementedError, "#{self.class} must implement #render_document"
      end

      # Render a single block.
      #
      # @param block   [ActionEditor::Block::Base]
      # @param options [Hash]
      # @return [String]
      def render_block(block, **options)
        raise NotImplementedError, "#{self.class} must implement #render_block"
      end

      protected

      # @return [ActionEditor::Configuration]
      def config
        ActionEditor.configuration
      end
    end
  end
end
