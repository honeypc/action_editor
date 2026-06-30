# frozen_string_literal: true

module ActionEditor
  module Block
    # Provides the search_text capability to blocks.
    # Mixed into Block::Base.
    module Search
      # Returns a flat string representing the text content of this block
      # for use with full-text search (PostgreSQL tsvector, Meilisearch, etc.)
      #
      # Override in subclasses to customize what is indexed.
      #
      # @return [String]
      def search_text
        text_parts = self.class.field_definitions.filter_map do |field|
          value = read_field(field.name)
          next if value.nil?

          extract_text_from_value(value, field)
        end

        text_parts.join(' ').squeeze(' ').strip
      end

      private

      def extract_text_from_value(value, field)
        case field.type
        when :string, :text
          value.to_s
        when :rich_text
          value.respond_to?(:to_plain_text) ? value.to_plain_text : value.to_s
        when :repeater, :array
          Array(value).map { |item| item.is_a?(Hash) ? item.values.join(' ') : item.to_s }.join(' ')
        when :blocks
          # Nested block collection
          value.respond_to?(:search_text) ? value.search_text : nil
        end
      end
    end
  end
end
