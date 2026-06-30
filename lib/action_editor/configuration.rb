# frozen_string_literal: true

module ActionEditor
  # Configuration holds all tunable knobs for the ActionEditor framework.
  # Access via ActionEditor.configure or ActionEditor.configuration.
  #
  # @example
  #   ActionEditor.configure do |config|
  #     config.default_adapter = :tiptap
  #     config.cache_store     = :memory_store
  #   end
  class Configuration
    # @!attribute [rw] default_adapter
    #   @return [Symbol] the default editor adapter (:editor_js, :tiptap, :lexical)
    attr_accessor :default_adapter

    # @!attribute [rw] renderer
    #   @return [Symbol, Class] the default renderer class or symbol
    attr_accessor :renderer

    # @!attribute [rw] cache_store
    #   @return [Symbol, Object] ActiveSupport-compatible cache store
    attr_accessor :cache_store

    # @!attribute [rw] cache_rendered_blocks
    #   @return [Boolean] whether to cache individually rendered blocks
    attr_accessor :cache_rendered_blocks

    # @!attribute [rw] attachment_service
    #   @return [Symbol] Active Storage service name
    attr_accessor :attachment_service

    # @!attribute [rw] allowed_block_types
    #   @return [Array<Symbol>, nil] whitelist of allowed block types; nil means all registered
    attr_accessor :allowed_block_types

    # @!attribute [rw] search_backend
    #   @return [Symbol] search backend (:pg, :elasticsearch, :meilisearch, :none)
    attr_accessor :search_backend

    # @!attribute [rw] sanitize_html
    #   @return [Boolean] whether to sanitize HTML output
    attr_accessor :sanitize_html

    # @!attribute [rw] html_sanitizer
    #   @return [Class] sanitizer class (must respond to .sanitize)
    attr_accessor :html_sanitizer

    # @!attribute [rw] versioning_enabled
    #   @return [Boolean] whether document versioning is active
    attr_accessor :versioning_enabled

    # @!attribute [rw] version_table_name
    #   @return [String] name of the versions table
    attr_accessor :version_table_name

    # @!attribute [rw] default_schema_version
    #   @return [Integer] current document schema version
    attr_accessor :default_schema_version

    # @!attribute [rw] partial_prefix
    #   @return [String] view path prefix for block partials
    attr_accessor :partial_prefix

    def initialize
      @default_adapter       = :editor_js
      @renderer              = :partial
      @cache_store           = :null_store
      @cache_rendered_blocks = false
      @attachment_service    = :local
      @allowed_block_types   = nil
      @search_backend        = :none
      @sanitize_html         = true
      @html_sanitizer        = nil # resolved lazily to ActionEditor::RichText::Sanitizer
      @versioning_enabled    = false
      @version_table_name    = 'action_editor_versions'
      @default_schema_version = 1
      @partial_prefix = 'action_editor/blocks'
    end

    # Returns a frozen duplicate suitable for reading.
    def freeze_and_validate!
      raise ArgumentError, 'default_adapter must be a Symbol' unless @default_adapter.is_a?(Symbol)

      freeze
    end
  end
end
