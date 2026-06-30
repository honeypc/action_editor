# frozen_string_literal: true

require 'json'

module ActionEditor
  module Serializer
    # Serializes a Document to canonical ActionEditor JSON.
    class JsonSerializer < Base
      def serialize(document)
        JSON.generate(document.to_h)
      end

      def serialize_block(block)
        JSON.generate(block.to_h)
      end
    end
  end
end
