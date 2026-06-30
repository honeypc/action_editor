# frozen_string_literal: true

module ActionEditor
  module Versioning
    # Base class for schema migrations.
    #
    # Each migration handles one version increment (e.g. v1 → v2).
    #
    # @example
    #   class V1ToV2Migration < ActionEditor::Versioning::Migration
    #     def self.from_version = 1
    #     def self.to_version   = 2
    #
    #     def up(document_hash)
    #       # Rename blocks from "hero_block" to "hero"
    #       document_hash["blocks"].each do |block|
    #         block["type"] = block["type"].sub("_block", "")
    #       end
    #       document_hash
    #     end
    #   end
    class Migration
      # @return [Integer] source schema version
      def self.from_version
        raise NotImplementedError
      end

      # @return [Integer] target schema version
      def self.to_version
        raise NotImplementedError
      end

      # Apply the migration to a document hash.
      # Must return the modified (or new) hash.
      #
      # @param document_hash [Hash]
      # @return [Hash]
      def up(document_hash)
        raise NotImplementedError
      end

      # Reverse the migration (optional).
      #
      # @param document_hash [Hash]
      # @return [Hash]
      def down(document_hash)
        raise NotImplementedError, "#{self.class} does not implement #down"
      end
    end
  end
end
