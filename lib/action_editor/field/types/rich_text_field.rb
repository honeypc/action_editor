# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      # Stores rich text as an ActionEditor::RichText::Content object.
      # The underlying storage is a Hash (ProseMirror-compatible JSON).
      class RichTextField < Base
        def type = :rich_text

        def cast(value)
          return nil if value.nil?

          case value
          when ActionEditor::RichText::Content
            value
          when Hash
            ActionEditor::RichText::Content.new(value)
          when String
            ActionEditor::RichText::Content.from_html(value)
          end
        end

        def serialize(value)
          value&.to_h
        end

        def deserialize(value)
          cast(value)
        end

        private

        def cast_value(value)
          cast(value)
        end
      end

      Field::Registry.register(:rich_text, RichTextField)
    end
  end
end
