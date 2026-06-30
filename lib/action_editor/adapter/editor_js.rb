# frozen_string_literal: true

module ActionEditor
  module Adapter
    # Adapter for Editor.js (https://editorjs.io)
    #
    # Editor.js payload format:
    #   {
    #     "time": 1234567890,
    #     "blocks": [
    #       { "type": "header", "data": { "text": "Hello", "level": 2 } },
    #       { "type": "paragraph", "data": { "text": "<b>World</b>" } },
    #       ...
    #     ],
    #     "version": "2.28.2"
    #   }
    #
    # This adapter translates Editor.js block types to ActionEditor block types.
    class EditorJs < Base
      # Maps Editor.js block types → ActionEditor block types
      BLOCK_TYPE_MAP = {
        'header' => 'heading',
        'paragraph' => 'paragraph',
        'image' => 'image',
        'quote' => 'quote',
        'code' => 'code',
        'list' => 'paragraph', # converted to rich text
        'delimiter' => 'divider',
        'raw' => 'html',
        'embed' => 'embed',
        'table' => 'html', # tables rendered as HTML
        'warning' => 'paragraph',
        'attaches' => 'attachment',
        'gallery' => 'gallery'
      }.freeze

      # Parse an Editor.js payload to an ActionEditor Document.
      #
      # @param payload [Hash, String]
      # @return [ActionEditor::Document]
      def parse(payload)
        data   = parse_payload(payload)
        blocks = Array(data['blocks'])

        collection = Document::BlockCollection.new

        blocks.each do |raw_block|
          block = translate_block(raw_block)
          collection.add(block) if block
        end

        Document.new(
          blocks: collection,
          metadata: { 'editor' => 'editor_js', 'editor_version' => data['version'] }
        )
      end

      # Convert an ActionEditor Document back to Editor.js format.
      #
      # @param document [ActionEditor::Document]
      # @return [Hash]
      def serialize(document)
        {
          'time' => Time.now.to_i * 1000,
          'blocks' => document.blocks.map { |block| serialize_block(block) }.compact,
          'version' => '2.28.2'
        }
      end

      private

      def translate_block(raw_block)
        raw_type  = raw_block['type'].to_s
        ae_type   = BLOCK_TYPE_MAP[raw_type] || raw_type
        raw_data  = raw_block['data'] || {}

        translated_data = translate_data(raw_type, raw_data)
        build_block(ae_type, translated_data)
      end

      def translate_data(raw_type, data)
        case raw_type
        when 'header'
          {
            'text' => data['text'],
            'level' => "h#{data['level'] || 2}"
          }
        when 'paragraph'
          {
            'content' => data['text']
          }
        when 'image'
          {
            'image' => { 'url' => data.dig('file', 'url') },
            'alt' => data['caption'],
            'caption' => data['caption']
          }
        when 'quote'
          {
            'content' => data['text'],
            'citation' => data['caption']
          }
        when 'code'
          {
            'code' => data['code']
          }
        when 'delimiter'
          {}
        when 'raw'
          { 'html' => data['html'] }
        when 'embed'
          {
            'url' => data['embed'],
            'caption' => data['caption']
          }
        when 'list'
          items = Array(data['items']).map { |i| "<li>#{i}</li>" }.join
          tag   = data['style'] == 'ordered' ? 'ol' : 'ul'
          { 'content' => "<#{tag}>#{items}</#{tag}>" }
        else
          data
        end
      end

      def serialize_block(block)
        case block.class.block_type
        when :heading
          {
            'type' => 'header',
            'data' => {
              'text' => block.text,
              'level' => block.level.to_s.sub('h', '').to_i
            }
          }
        when :paragraph
          {
            'type' => 'paragraph',
            'data' => { 'text' => block.content&.to_html.to_s }
          }
        when :image
          img = block.image || {}
          {
            'type' => 'image',
            'data' => {
              'file' => { 'url' => img['url'] },
              'caption' => block.caption.to_s
            }
          }
        when :quote
          {
            'type' => 'quote',
            'data' => {
              'text' => block.content&.to_plain_text.to_s,
              'caption' => block.citation.to_s
            }
          }
        when :code
          {
            'type' => 'code',
            'data' => { 'code' => block.code }
          }
        when :divider
          { 'type' => 'delimiter', 'data' => {} }
        when :html
          { 'type' => 'raw', 'data' => { 'html' => block.html } }
        else
          { 'type' => block.class.block_type.to_s, 'data' => block.to_h['data'] }
        end
      end
    end
  end
end
