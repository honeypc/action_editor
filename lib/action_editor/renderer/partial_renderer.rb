# frozen_string_literal: true

module ActionEditor
  module Renderer
    # Renders blocks and documents via Rails view partials.
    # Requires a Rails view context (ActionView::Base).
    #
    # Partial lookup order:
    #   1. app/views/action_editor/blocks/<block_type>.html.erb (application override)
    #   2. action_editor/app/views/action_editor/blocks/<block_type>.html.erb (gem default)
    class PartialRenderer < Base
      # @param view_context [ActionView::Base]
      def initialize(view_context)
        @view_context = view_context
      end

      # Render a full document using the _document partial.
      #
      # @param document [ActionEditor::Document]
      # @param layout   [String, nil]
      # @return [String]
      def render_document(document, layout: nil, **)
        partial = 'action_editor/document/document'
        locals  = { document: document, renderer: self }

        if layout
          @view_context.render(layout: layout) do
            @view_context.render(partial, locals: locals)
          end
        else
          @view_context.render(partial, locals: locals)
        end
      end

      # Render a single block using its corresponding partial.
      #
      # @param block   [ActionEditor::Block::Base]
      # @param layout  [String, nil]
      # @param locals  [Hash]
      # @return [String]
      def render_block(block, layout: nil, locals: {}, **)
        partial = block_partial_path(block)
        block_locals = locals.merge(block: block)

        maybe_cached(block) do
          @view_context.render(partial, locals: block_locals)
        end
      end

      private

      def block_partial_path(block)
        "#{config.partial_prefix}/#{block.class.block_type}"
      end

      def maybe_cached(block, &render_proc)
        return render_proc.call unless config.cache_rendered_blocks

        cache_key = "action_editor/block/#{block.class.block_type}/#{block.block_id}"
        @view_context.cache(cache_key, &render_proc)
      end
    end
  end
end
