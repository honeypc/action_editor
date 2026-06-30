# frozen_string_literal: true

module ActionEditor
  module Search
    # Extracts a flat, concatenated text string from a Document for full-text
    # search indexing (PostgreSQL tsvector, Meilisearch, Elasticsearch, etc.)
    #
    # @example
    #   extractor = ActionEditor::Search::Extractor.new
    #   text = extractor.extract(page.content)
    #   # => "Welcome to ActionEditor Build Rails-native content editors..."
    class Extractor
      # Extract all text from a Document.
      #
      # @param document [ActionEditor::Document]
      # @return [String]
      def extract(document)
        document.search_text
      end

      # Extract and normalize text for pg_search.
      # Strips extra whitespace, normalizes Unicode, removes special chars.
      #
      # @param document [ActionEditor::Document]
      # @return [String]
      def extract_normalized(document)
        text = extract(document)
        text.unicode_normalize(:nfkc)
            .gsub(/[^\p{L}\p{N}\s]/, ' ')
            .squeeze(' ')
            .strip
      end

      # Extract text grouped by block, useful for block-level indexing.
      #
      # @param document [ActionEditor::Document]
      # @return [Array<Hash{id: String, type: Symbol, text: String}>]
      def extract_by_block(document)
        document.blocks.filter_map do |block|
          text = block.search_text
          next if text.blank?

          {
            id: block.block_id,
            type: block.class.block_type,
            text: text
          }
        end
      end
    end
  end
end
