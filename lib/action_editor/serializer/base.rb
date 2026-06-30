# frozen_string_literal: true

module ActionEditor
  module Serializer
    # Abstract base class for all serializers.
    #
    # A serializer converts a Document or Block to a target format.
    class Base
      # Serialize a full document.
      #
      # @param document [ActionEditor::Document]
      # @return [String]
      def serialize(document)
        raise NotImplementedError
      end

      # Serialize a single block.
      #
      # @param block [ActionEditor::Block::Base]
      # @return [String]
      def serialize_block(block)
        raise NotImplementedError
      end
    end
  end
end
