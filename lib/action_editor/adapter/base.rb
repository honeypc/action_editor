# frozen_string_literal: true

module ActionEditor
  module Adapter
    # Abstract base class for all editor adapters.
    #
    # An adapter is responsible for translating between an editor's native
    # payload format and ActionEditor's canonical Document model.
    #
    # Each adapter must implement:
    #   - parse(payload)     → ActionEditor::Document
    #   - serialize(document) → Hash (editor-native payload)
    #
    # @abstract
    class Base
      # Parse an editor payload into an ActionEditor Document.
      #
      # @param payload [Hash, String] the raw editor payload
      # @return [ActionEditor::Document]
      def parse(payload)
        raise NotImplementedError, "#{self.class} must implement #parse"
      end

      # Convert an ActionEditor Document back to the editor's native format.
      #
      # @param document [ActionEditor::Document]
      # @return [Hash]
      def serialize(document)
        raise NotImplementedError, "#{self.class} must implement #serialize"
      end

      protected

      # Parse a JSON string payload to a Hash.
      #
      # @param payload [Hash, String]
      # @return [Hash]
      def parse_payload(payload)
        case payload
        when String then JSON.parse(payload)
        when Hash   then payload
        else raise AdapterError, "#{self.class} received unexpected payload type: #{payload.class}"
        end
      end

      # Build a block instance from type + data hash.
      #
      # @param type [String, Symbol]
      # @param data [Hash]
      # @return [ActionEditor::Block::Base, nil]
      def build_block(type, data)
        block_class = ActionEditor.registry.find(type)
        return nil unless block_class

        block_class.from_h({ 'type' => type.to_s, 'data' => data })
      end
    end
  end
end
