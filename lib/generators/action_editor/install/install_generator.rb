# frozen_string_literal: true

require 'rails/generators'
require 'rails/generators/active_record'

module ActionEditor
  module Generators
    # rails generate action_editor:install
    #
    # Installs ActionEditor into the host Rails application:
    #   - Creates the initializer
    #   - Copies the migration for the optional versions table
    #   - Provides a getting-started banner
    class InstallGenerator < Rails::Generators::Base
      include Rails::Generators::Migration

      source_root File.expand_path('templates', __dir__)

      desc 'Install ActionEditor into your Rails application'

      def self.next_migration_number(path)
        ActiveRecord::Generators::Base.next_migration_number(path)
      end

      def create_initializer
        template 'initializer.rb', 'config/initializers/action_editor.rb'
      end

      def copy_migration
        migration_template 'create_action_editor_versions.rb',
                           'db/migrate/create_action_editor_versions.rb'
      end

      def mount_routes
        route 'mount ActionEditor::Engine => "/action_editor"'
      end

      def show_readme
        readme 'README.md' if behavior == :invoke
      end
    end
  end
end
