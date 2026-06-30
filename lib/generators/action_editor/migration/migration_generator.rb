# frozen_string_literal: true

require 'rails/generators'

module ActionEditor
  module Generators
    # rails generate action_editor:migration Page content
    #
    # Generates a migration to add a JSONB content column to an existing table.
    class MigrationGenerator < Rails::Generators::Base
      include Rails::Generators::Migration

      source_root File.expand_path('templates', __dir__)

      argument :model_name, type: :string,  desc: 'The model name (e.g. Page)'
      argument :column_name, type: :string, desc: 'The column name (e.g. content)', default: 'content'

      def self.next_migration_number(path)
        ActiveRecord::Generators::Base.next_migration_number(path)
      end

      def create_migration
        migration_template 'add_column_migration.rb',
                           "db/migrate/add_#{column_name}_to_#{table_name}.rb"
      end

      private

      def table_name
        model_name.underscore.pluralize
      end
    end
  end
end
