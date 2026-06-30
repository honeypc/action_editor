# frozen_string_literal: true

module ActionEditor
  # Controller helpers for ActionEditor integration.
  # Automatically included into ActionController::Base via the engine.
  #
  # @example
  #   class PagesController < ApplicationController
  #     def update
  #       @page.content = action_editor_document(params)
  #     end
  #
  #     private
  #
  #     def page_params
  #       params.require(:page).permit(:title, action_editor_params(:content))
  #     end
  #   end
  module ControllerHelpers
    extend ActiveSupport::Concern

    # Returns the permitted parameter structure for an action_editor field.
    #
    # @param field_name [Symbol] the document field name
    # @return [Hash] suitable for use with .permit()
    def action_editor_params(field_name = :content)
      {
        field_name => [
          :version,
          {
            metadata: {},
            blocks: [
              :type, :id, :version,
              { data: {} }
            ]
          }
        ]
      }
    end

    # Parse an ActionEditor document from the request parameters.
    #
    # @param params_hash [Hash, ActionController::Parameters]
    # @param field_name  [Symbol]
    # @param adapter     [Symbol, nil] override the default adapter
    # @return [ActionEditor::Document]
    def action_editor_document(params_hash, field_name: :content, adapter: nil)
      raw = params_hash[field_name]
      return Document.empty if raw.blank?

      # If the payload looks like a raw editor payload (not ActionEditor format),
      # route it through the adapter
      if raw.is_a?(ActionController::Parameters) || raw.is_a?(Hash)
        raw = raw.to_unsafe_h if raw.respond_to?(:to_unsafe_h)

        if raw.key?('blocks') && raw['blocks'].first&.key?('data')
          # ActionEditor canonical format
          Document.from_h(raw)
        else
          # Route through adapter
          adapter_name = adapter || ActionEditor.configuration.default_adapter
          adapter_instance = resolve_adapter(adapter_name)
          adapter_instance.parse(raw)
        end
      elsif raw.is_a?(String)
        Document.from_json(raw)
      else
        Document.empty
      end
    end

    private

    def resolve_adapter(name)
      case name.to_sym
      when :editor_js then Adapter::EditorJs.new
      when :tiptap    then Adapter::Tiptap.new
      when :lexical   then Adapter::Lexical.new
      else raise AdapterError, "Unknown adapter: #{name}"
      end
    end
  end
end
