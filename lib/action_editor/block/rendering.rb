# frozen_string_literal: true

module ActionEditor
  module Block
    # Provides rendering capability to blocks.
    # Mixed into Block::Base.
    module Rendering
      # Render this block using the configured renderer.
      # In a Rails context this delegates to a partial lookup.
      #
      # @param context [Object, nil] a view context (ActionView::Base) or controller
      # @param layout  [String, nil] optional layout wrapper partial
      # @param locals  [Hash]       additional local variables for the partial
      # @return [String] HTML-safe rendered output
      def render(context: nil, layout: nil, locals: {})
        ActiveSupport::Notifications.instrument('action_editor.render_block', block_type: self.class.block_type) do
          renderer = resolve_renderer(context)
          renderer.render_block(self, layout: layout, locals: locals)
        end
      end

      private

      def resolve_renderer(context)
        if context.respond_to?(:render)
          ActionEditor::Renderer::PartialRenderer.new(context)
        else
          ActionEditor::Renderer::HtmlRenderer.new
        end
      end
    end
  end
end
