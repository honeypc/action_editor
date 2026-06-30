# frozen_string_literal: true

ActionEditor.configure do |config|
  # Default editor adapter. Options: :editor_js, :tiptap, :lexical
  config.default_adapter = :editor_js

  # Renderer. Options: :partial (requires Rails view context)
  config.renderer = :partial

  # Partial prefix for block views. Override to use your own partials.
  # config.partial_prefix = "action_editor/blocks"

  # Cache rendered blocks using Rails.cache
  # config.cache_rendered_blocks = true
  # config.cache_store = :memory_store

  # Active Storage service for attachments
  # config.attachment_service = :local

  # HTML sanitization (recommended: true)
  config.sanitize_html = true

  # Document versioning
  # config.versioning_enabled = true
  # config.version_table_name = "action_editor_versions"

  # Search backend. Options: :none, :pg
  # config.search_backend = :pg
end
