# frozen_string_literal: true

module ActionEditor
  module Adapter
    # Adapter for Tiptap (ProseMirror-based).
    #
    # Tiptap stores content as a ProseMirror JSON document:
    #   {
    #     "type": "doc",
    #     "content": [
    #       { "type": "heading", "attrs": { "level": 1 }, "content": [{ "type": "text", "text": "Hello" }] },
    #       { "type": "paragraph", "content": [{ "type": "text", "text": "World" }] },
    #       ...
    #     ]
    #   }
    #
    # This adapter translates the ProseMirror node tree to ActionEditor blocks.
    # Rich text content is stored as ProseMirror JSON within rich_text fields.
    class Tiptap < Base
      # Parse a Tiptap/ProseMirror JSON payload into an ActionEditor Document.
      #
      # @param payload [Hash, String]
      # @return [ActionEditor::Document]
      def parse(payload)
        data  = parse_payload(payload)
        nodes = Array(data['content'])

        collection = Document::BlockCollection.new
        nodes.each do |node|
          block = translate_node(node)
          collection.add(block) if block
        end

        Document.new(
          blocks: collection,
          metadata: { 'editor' => 'tiptap' }
        )
      end

      # Convert an ActionEditor Document back to Tiptap ProseMirror JSON.
      #
      # @param document [ActionEditor::Document]
      # @return [Hash]
      def serialize(document)
        nodes = document.blocks.filter_map { |block| serialize_block(block) }
        { 'type' => 'doc', 'content' => nodes }
      end

      private

      def translate_node(node)
        type  = node['type'].to_s
        attrs = node['attrs'] || {}
        inner = node['content'] || []

        case type
        when 'heading'
          level = "h#{attrs['level'] || 2}"
          build_block(:heading, { 'text' => extract_text(inner), 'level' => level })
        when 'paragraph'
          # If it has marks/complex content, store as rich text
          build_block(:paragraph, { 'content' => node })
        when 'blockquote'
          build_block(:quote, { 'content' => first_paragraph_node(inner) })
        when 'codeBlock'
          build_block(:code, { 'code' => extract_text(inner), 'language' => attrs['language'] })
        when 'horizontalRule'
          build_block(:divider, {})
        when 'image'
          build_block(:image, {
                        'image' => { 'url' => attrs['src'] },
                        'alt' => attrs['alt'],
                        'caption' => attrs['title']
                      })
        else
          # Unknown node — store as a paragraph containing its text
          text = extract_text(inner)
          build_block(:paragraph, { 'content' => { 'type' => 'doc', 'content' => [node] } }) if text.present?
        end
      end

      def serialize_block(block)
        case block.class.block_type
        when :heading
          {
            'type' => 'heading',
            'attrs' => { 'level' => block.level.to_s.sub('h', '').to_i },
            'content' => [{ 'type' => 'text', 'text' => block.text.to_s }]
          }
        when :paragraph
          content = block.content
          if content.is_a?(RichText::Content)
            content.to_h.merge('type' => 'paragraph')
          else
            {
              'type' => 'paragraph',
              'content' => [{ 'type' => 'text', 'text' => block.content.to_s }]
            }
          end
        when :quote
          {
            'type' => 'blockquote',
            'content' => [
              {
                'type' => 'paragraph',
                'content' => [{ 'type' => 'text', 'text' => block.content&.to_plain_text.to_s }]
              }
            ]
          }
        when :code
          {
            'type' => 'codeBlock',
            'attrs' => { 'language' => block.language.to_s },
            'content' => [{ 'type' => 'text', 'text' => block.code.to_s }]
          }
        when :divider
          { 'type' => 'horizontalRule' }
        when :image
          img = block.image || {}
          {
            'type' => 'image',
            'attrs' => { 'src' => img['url'], 'alt' => block.alt, 'title' => block.caption }
          }
        end
      end

      def extract_text(nodes)
        Array(nodes).filter_map { |n| n['text'] || extract_text(n['content']) }.join
      end

      def first_paragraph_node(nodes)
        nodes.find { |n| n['type'] == 'paragraph' } || nodes.first
      end
    end
  end
end
