# frozen_string_literal: true

require 'json'

module ActionEditor
  module Renderer
    # Renders documents to canonical ActionEditor JSON.
    class JsonRenderer < Base
      def render_document(document, **)
        JSON.generate(document.to_h)
      end

      def render_block(block, **)
        JSON.generate(block.to_h)
      end
    end
  end
end
