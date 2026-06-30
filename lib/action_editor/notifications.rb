# frozen_string_literal: true

module ActionEditor
  # Namespace for ActiveSupport::Notifications events emitted by ActionEditor.
  #
  # Subscribe to these events to add custom instrumentation:
  #
  #   ActiveSupport::Notifications.subscribe("action_editor.render") do |event|
  #     Rails.logger.info "Rendered #{event.payload[:block_count]} blocks in #{event.duration}ms"
  #   end
  module Notifications
    # All events emitted by ActionEditor:
    #
    #   action_editor.render            — a full document was rendered
    #                                     payload: { block_count: Integer }
    #
    #   action_editor.render_block      — a single block was rendered
    #                                     payload: { block_type: Symbol }
    #
    #   action_editor.serialize         — a document was serialized
    #                                     payload: { format: Symbol }
    #
    #   action_editor.validate          — a document or block was validated
    #                                     payload: { valid: Boolean }
    #
    #   action_editor.search_index      — search text was extracted and indexed
    #                                     payload: { model_class:, record_id:, field:, search_text: }
    #
    EVENTS = %w[
      action_editor.render
      action_editor.render_block
      action_editor.serialize
      action_editor.validate
      action_editor.search_index
    ].freeze
  end
end
