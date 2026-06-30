# frozen_string_literal: true

require 'json'

module ActionEditor
  module Block
    # Provides serialization (to_h / from_h / to_json) to blocks.
    # Mixed into Block::Base.
    module Serialization
      # Serialize this block to a plain Ruby Hash.
      # This is the canonical ActionEditor document format.
      #
      # @return [Hash]
      def to_h
        {
          'type' => self.class.block_type.to_s,
          'id' => block_id,
          'version' => self.class.schema_version,
          'data' => serialize_fields
        }
      end

      # @return [String] JSON representation
      def to_json(*)
        JSON.generate(to_h)
      end

      # Build a block instance from a plain Hash (deserialization).
      #
      # @param data [Hash]
      # @return [self]
      def self.included(base)
        base.extend(ClassMethods)
      end

      module ClassMethods
        # Deserialize a block from a hash (e.g. from JSONB).
        #
        # @param hash [Hash]
        # @return [Block::Base]
        def from_h(hash)
          hash  = hash.transform_keys(&:to_s)
          data  = hash['data'] || {}
          block = new

          block.block_id = hash['id'] if hash['id']

          field_definitions.each do |field|
            raw_value = data[field.name.to_s]
            block.write_field(field.name, field.cast(raw_value))
          end

          block
        end
      end

      private

      def serialize_fields
        self.class.field_definitions.each_with_object({}) do |field, hash|
          value = read_field(field.name)
          hash[field.name.to_s] = field.serialize(value)
        end
      end
    end
  end
end
