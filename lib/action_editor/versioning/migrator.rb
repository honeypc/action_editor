# frozen_string_literal: true

module ActionEditor
  module Versioning
    # Applies a chain of migrations to bring a document from one schema
    # version to another.
    #
    # @example
    #   migrator = ActionEditor::Versioning::Migrator.new
    #   migrator.register(V1ToV2Migration)
    #   migrator.register(V2ToV3Migration)
    #
    #   document = migrator.migrate(document, from: 1, to: 3)
    class Migrator
      def initialize
        @migrations = {}
      end

      # Register a migration class.
      #
      # @param migration_class [Class] subclass of Migration
      def register(migration_class)
        key = [migration_class.from_version, migration_class.to_version]
        @migrations[key] = migration_class
      end

      # Apply migrations to upgrade (or downgrade) a document.
      #
      # @param document [ActionEditor::Document]
      # @param from     [Integer] current schema version
      # @param to       [Integer] target schema version
      # @return [ActionEditor::Document]
      def migrate(document, from:, to:)
        return document if from == to

        hash = document.to_h

        if from < to
          (from...to).each do |v|
            hash = apply_up(hash, from: v, to: v + 1)
            hash['version'] = v + 1
          end
        else
          (to...from).reverse_each do |v|
            hash = apply_down(hash, from: v + 1, to: v)
            hash['version'] = v
          end
        end

        Document.from_h(hash)
      end

      private

      def apply_up(hash, from:, to:)
        migration_class = @migrations[[from, to]]
        unless migration_class
          raise MigrationError,
                "No migration registered for v#{from} → v#{to}. " \
                'Register one with ActionEditor::Versioning::Migrator#register.'
        end

        migration_class.new.up(hash)
      end

      def apply_down(hash, from:, to:)
        migration_class = @migrations[[to, from]]
        raise MigrationError, "No migration registered for v#{from} → v#{to} (down)." unless migration_class

        migration_class.new.down(hash)
      end
    end
  end
end
