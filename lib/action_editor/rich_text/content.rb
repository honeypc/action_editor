# frozen_string_literal: true

module ActionEditor
  module RichText
    # Represents a rich text value stored in ActionEditor's internal format.
    #
    # Internally, content is stored as a ProseMirror-compatible JSON Hash.
    # This format is editor-independent and can be rendered to HTML, Markdown,
    # or plain text without a JavaScript runtime.
    #
    # @example
    #   content = ActionEditor::RichText::Content.new({
    #     "type" => "doc",
    #     "content" => [
    #       { "type" => "paragraph", "content" => [{ "type" => "text", "text" => "Hello" }] }
    #     ]
    #   })
    #   content.to_html      # => "<p>Hello</p>"
    #   content.to_plain_text # => "Hello"
    class Content
      attr_reader :document

      # @param document [Hash] ProseMirror-compatible JSON
      def initialize(document = nil)
        @document = case document
                    when Hash   then document.transform_keys(&:to_s)
                    when String then { 'type' => 'doc', 'content' => [text_node(document)] }
                    when nil    then empty_doc
                    else empty_doc
                    end
      end

      # Build a Content from an HTML string.
      #
      # @param html [String]
      # @return [Content]
      def self.from_html(html)
        # Store raw HTML as a single text node for now.
        # In production, parse HTML → ProseMirror AST with a gem or JS interop.
        new({ 'type' => 'doc', 'content' => [{ 'type' => 'html', 'html' => html.to_s }] })
      end

      # Render to an HTML string.
      #
      # @return [String]
      def to_html
        RichText::Renderer.new.to_html(@document)
      end

      # Render to plain text (for search indexing / previews).
      #
      # @return [String]
      def to_plain_text
        RichText::Renderer.new.to_plain_text(@document)
      end

      # Render to Markdown.
      #
      # @return [String]
      def to_markdown
        RichText::Renderer.new.to_markdown(@document)
      end

      # Serialize to a plain Ruby Hash (for JSON storage).
      #
      # @return [Hash]
      def to_h
        @document
      end

      # @return [String] JSON representation
      def to_json(*)
        JSON.generate(@document)
      end

      # @return [String] plain text representation
      def to_s
        to_plain_text
      end

      # @return [Boolean]
      def blank?
        to_plain_text.strip.empty?
      end



      def ==(other)
        other.is_a?(Content) && other.document == @document
      end

      def inspect
        "#<ActionEditor::RichText::Content text=#{to_plain_text.truncate(50).inspect}>"
      end

      private

      def empty_doc
        { 'type' => 'doc', 'content' => [] }
      end

      def text_node(text)
        { 'type' => 'paragraph', 'content' => [{ 'type' => 'text', 'text' => text.to_s }] }
      end
    end
  end
end
