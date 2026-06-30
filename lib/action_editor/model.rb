# frozen_string_literal: true

module ActionEditor
  # Provides the `has_action_editor` class macro for ActiveRecord models.
  #
  # @example
  #   class Page < ApplicationRecord
  #     has_action_editor :content
  #     has_action_editor :sidebar, schema: BlogSidebarSchema
  #   end
  module Model
    extend ActiveSupport::Concern

    included do
      # Track all declared action_editor fields on this model
      class_attribute :action_editor_fields, default: [], instance_writer: false
    end

    class_methods do
      # Declare a structured content field backed by JSONB.
      #
      # @param field_name [Symbol]       attribute name (maps to JSONB column)
      # @param schema     [Class, nil]   optional Document::Schema class
      # @param adapter    [Symbol, nil]  override default adapter
      def has_action_editor(field_name, schema: nil, adapter: nil)
        field_name = field_name.to_sym

        # Register the attribute with our custom type
        attribute field_name, ActionEditor::AttributeSerializer.new if defined?(ActionEditor::AttributeSerializer)

        # Track this field
        self.action_editor_fields = (action_editor_fields + [field_name]).freeze

        # Ensure the document is never nil
        before_validation do
          current = public_send(field_name)
          public_send(:"#{field_name}=", Document.empty) if current.nil? || !current.is_a?(Document)
        end

        # Schema metadata (for generator / introspection use)
        instance_variable_set(:"@action_editor_schema_#{field_name}", schema)
        instance_variable_set(:"@action_editor_adapter_#{field_name}",
                              adapter || ActionEditor.configuration.default_adapter)

        # Schema-level class method introspection
        define_singleton_method(:"action_editor_schema_for_#{field_name}") do
          instance_variable_get(:"@action_editor_schema_#{field_name}")
        end

        # Include validation concern (idempotent)
        include ActionEditor::Validatable unless ancestors.include?(ActionEditor::Validatable)
      end
    end
  end
end

# Auto-include into ActiveRecord::Base if loaded
ActiveSupport.on_load(:active_record) do
  include ActionEditor::Model
end
