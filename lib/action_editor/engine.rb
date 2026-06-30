# frozen_string_literal: true

module ActionEditor
  # The Rails engine that integrates ActionEditor with the host application.
  # Handles autoloading, helper injection, initializers, and route mounting.
  class Engine < Rails::Engine
    isolate_namespace ActionEditor

    config.action_editor = ActionEditor.configuration

    initializer 'action_editor.configuration' do
      # Allow apps to configure ActionEditor in initializers
    end

    initializer 'action_editor.helpers' do
      ActiveSupport.on_load(:action_view) do
        include ActionEditor::ActionEditorHelper
      end
    end

    initializer 'action_editor.controller_helpers' do
      ActiveSupport.on_load(:action_controller_base) do
        include ActionEditor::ControllerHelpers

        helper ActionEditor::ActionEditorHelper
      end
    end

    initializer 'action_editor.active_record' do
      ActiveSupport.on_load(:active_record) do
        include ActionEditor::Model
      end
    end

    initializer 'action_editor.register_default_blocks' do
      # Built-in blocks are autoloaded from app/blocks/ by the engine
    end

    # Expose routes for direct upload endpoint
    def self.routes
      @routes ||= ActionDispatch::Routing::RouteSet.new.tap do |routes|
        routes.draw do
          namespace :action_editor do
            resources :attachments, only: [:create]
          end
        end
      end
    end
  end
end
