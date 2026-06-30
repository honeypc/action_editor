# frozen_string_literal: true

module ActionEditor
  module Adapter
    # Adapter for Meta's Lexical editor.
    #
    # Lexical stores content as a flat node tree:
    #   {
    #     "root": {
    #       "children": [
    #         {
    #           "type": "heading",
    #           "tag": "h1",
    #           "children": [{ "type": "text", "text": "Hello" }]
    #         },
    #         {
    #           "type": "paragraph",
    #           "children": [{ "type": "text", "text": "World" }]
    #         }
    #       ],
    #       "direction": "ltr",
    #       "type": "root"
    #     }
    #   }
    class Lexical < Base
      # Parse a Lexical JSON payload into an ActionEditor Document.
      #
      # @param payload [Hash, String]
      # @return [ActionEditor::Document]
      def parse(payload)
        data     = parse_payload(payload)
        root     = data['root'] || {}
        children = Array(root['children'])

        collection = Document::BlockCollection.new

        children.each do |node|
          block = translate_node(node)
          collection.add(block) if block
        end

        Document.new(
          blocks: collection,
          metadata: { 'editor' => 'lexical' }
        )
      end

      # Convert an ActionEditor Document to Lexical JSON format.
      #
      # @param document [ActionEditor::Document]
      # @return [Hash]
      def serialize(document)
        nodes = document.blocks.filter_map { |block| serialize_block(block) }
        {
          'root' => {
            'children' => nodes,
            'direction' => 'ltr',
            'format' => '',
            'indent' => 0,
            'type' => 'root',
            'version' => 1
          }
        }
      end

      private

      def translate_node(node)
        type = node['type'].to_s

        case type
        when 'heading'
          level = node['tag'] || 'h2'
          build_block(:heading, { 'text' => extract_text(node['children']), 'level' => level })
        when 'paragraph'
          build_block(:paragraph, { 'content' => node_to_prosemirror(node) })
        when 'quote'
          build_block(:quote, { 'content' => node_to_prosemirror(node) })
        when 'code'
          build_block(:code, { 'code' => extract_text(node['children']), 'language' => node['language'] })
        when 'horizontalrule'
          build_block(:divider, {})
        when 'image'
          build_block(:image, {
                        'image' => { 'url' => node['src'] },
                        'alt' => node['altText'],
                        'caption' => node['caption']
                      })
        end
      end

      def serialize_block(block)
        case block.class.block_type
        when :heading
          {
            'type' => 'heading',
            'tag' => block.level.to_s,
            'children' => [{ 'type' => 'text', 'text' => block.text.to_s, 'version' => 1 }],
            'direction' => 'ltr',
            'format' => '',
            'indent' => 0,
            'version' => 1
          }
        when :paragraph
          {
            'type' => 'paragraph',
            'children' => [{ 'type' => 'text', 'text' => block.content&.to_plain_text.to_s, 'version' => 1 }],
            'direction' => 'ltr',
            'format' => '',
            'indent' => 0,
            'version' => 1
          }
        when :code
          {
            'type' => 'code',
            'children' => [{ 'type' => 'text', 'text' => block.code.to_s, 'version' => 1 }],
            'language' => block.language.to_s,
            'direction' => 'ltr',
            'format' => '',
            'indent' => 0,
            'version' => 1
          }
        when :divider
          { 'type' => 'horizontalrule', 'version' => 1 }
        end
      end

      def extract_text(children)
        Array(children).filter_map do |child|
          child['text'] || extract_text(child['children'])
        end.join
      end

      # Converts a Lexical node to a ProseMirror-compatible hash for RichText::Content
      def node_to_prosemirror(node)
        children = Array(node['children']).map do |child|
          { 'type' => 'text', 'text' => child['text'].to_s }
        end
        { 'type' => 'paragraph', 'content' => children }
      end
    end
  end
end
