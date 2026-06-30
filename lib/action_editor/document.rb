# frozen_string_literal: true

require 'json'

module ActionEditor
  # The top-level document object that wraps a collection of blocks.
  #
  # This is what `page.content` returns. It provides the full public API:
  #   - blocks       — ordered BlockCollection
  #   - render       — render to HTML using the configured renderer
  #   - to_json      — canonical ActionEditor JSON
  #   - to_html      — HTML string
  #   - to_markdown  — Markdown string
  #   - to_text      — plain text string
  #   - search_text  — flat string for full-text indexing
  #
  # @example
  #   doc = page.content
  #   doc.blocks.add(HeroBlock.new(title: "Hello"))
  #   doc.render(context: self)
  class Document
    SCHEMA_VERSION = 1

    # @return [Document::BlockCollection]
    attr_reader :blocks

    # @return [Integer] schema version stored in the document
    attr_reader :version

    # @return [Hash] arbitrary document-level metadata
    attr_accessor :metadata

    def initialize(blocks: nil, version: SCHEMA_VERSION, metadata: {})
      @blocks   = blocks || BlockCollection.new
      @version  = version
      @metadata = metadata || {}
    end

    # Serialize to canonical ActionEditor JSON format.
    #
    # @return [String]
    def to_json(*)
      JSON.generate(to_h)
    end

    # Serialize to a plain Ruby Hash.
    #
    # @return [Hash]
    def to_h
      {
        'version' => @version,
        'metadata' => @metadata,
        'blocks' => @blocks.to_a_serialized
      }
    end

    # Render to an HTML string.
    # In a Rails view context, use render(context: self) instead.
    #
    # @param context [Object, nil] ActionView context for partial rendering
    # @param layout  [String, nil] optional layout wrapper
    # @return [String]
    def render(context: nil, layout: nil)
      ActiveSupport::Notifications.instrument('action_editor.render', block_count: @blocks.size) do
        if context.respond_to?(:render)
          ActionEditor::Renderer::PartialRenderer.new(context).render_document(self, layout: layout)
        else
          ActionEditor::Renderer::HtmlRenderer.new.render_document(self)
        end
      end
    end

    # Serialize to HTML string (no Rails context required).
    #
    # @return [String]
    def to_html
      ActionEditor::Renderer::HtmlRenderer.new.render_document(self)
    end

    # Serialize to Markdown string.
    #
    # @return [String]
    def to_markdown
      ActionEditor::Serializer::MarkdownSerializer.new.serialize(self)
    end

    # Serialize to plain text string.
    #
    # @return [String]
    def to_text
      ActionEditor::Serializer::TextSerializer.new.serialize(self)
    end

    # Returns a flat string suitable for full-text search indexing.
    #
    # @return [String]
    delegate :search_text, to: :@blocks

    # Check validity of all contained blocks.
    #
    # @return [Boolean]
    def valid?
      @blocks.validate_all.empty?
    end

    # @return [Hash{String=>Array<String>}] block_id => errors
    def errors_by_block
      @blocks.validate_all
    end

    # Build a Document from a serialized hash (e.g. from JSONB).
    #
    # @param data [Hash]
    # @return [Document]
    def self.from_h(data)
      return new if data.blank?

      data     = data.transform_keys(&:to_s)
      version  = data['version'] || SCHEMA_VERSION
      metadata = data['metadata'] || {}
      raw_blocks = Array(data['blocks'])

      collection = BlockCollection.new
      raw_blocks.each do |block_hash|
        block_hash = block_hash.transform_keys(&:to_s)
        type       = block_hash['type']
        next unless type

        block_class = ActionEditor.registry.find(type)
        unless block_class
          warn "[ActionEditor] Unknown block type '#{type}' — skipping"
          next
        end

        collection.add(block_class.from_h(block_hash))
      end

      new(blocks: collection, version: version, metadata: metadata)
    end

    # Build from a JSON string.
    #
    # @param json [String]
    # @return [Document]
    def self.from_json(json)
      from_h(JSON.parse(json))
    end

    # Empty document (no blocks).
    #
    # @return [Document]
    def self.empty
      new
    end

    def ==(other)
      other.is_a?(Document) &&
        other.blocks == @blocks &&
        other.version == @version
    end

    def inspect
      "#<ActionEditor::Document version=#{@version} blocks=#{@blocks.size}>"
    end

    def to_s
      inspect
    end
  end
end
