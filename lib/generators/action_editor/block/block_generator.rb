# frozen_string_literal: true

require 'rails/generators'

module ActionEditor
  module Generators
    # rails generate action_editor:block HeroSection
    #
    # Generates:
    #   app/blocks/hero_section_block.rb
    #   app/views/action_editor/blocks/_hero_section.html.erb
    class BlockGenerator < Rails::Generators::NamedBase
      source_root File.expand_path('templates', __dir__)

      desc 'Generate an ActionEditor block class and its view partial'

      argument :fields,
               type: :array,
               default: [],
               banner: 'field:type field:type',
               desc: 'Block fields (e.g. title:string body:rich_text image:image)'

      def create_block_file
        template 'block.rb', "app/blocks/#{file_name}_block.rb"
      end

      def create_partial_file
        template 'block_partial.html.erb',
                 "app/views/action_editor/blocks/_#{file_name}.html.erb"
      end

      def show_instructions
        say ''
        say 'Block created! Register it in config/initializers/action_editor.rb:', :green
        say "  ActionEditor.register #{class_name}Block"
        say ''
        say 'Or add the following to your initializer to auto-register all app/blocks:', :yellow
        say "  Dir[Rails.root.join('app/blocks/**/*_block.rb')].each { |f| require f }"
      end

      private

      def parsed_fields
        fields.map do |field|
          parts = field.split(':')
          { name: parts[0], type: parts[1] || 'string' }
        end
      end

      def block_type
        file_name
      end
    end
  end
end
