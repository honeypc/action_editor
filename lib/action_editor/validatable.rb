# frozen_string_literal: true

module ActionEditor
  # Propagates block-level validation errors into the parent ActiveRecord model.
  #
  # Included in models that use has_action_editor.
  module Validatable
    extend ActiveSupport::Concern

    included do
      # Validate each action_editor field on save
      validate :validate_action_editor_documents
    end

    private

    def validate_action_editor_documents
      self.class.action_editor_fields.each do |field_name|
        document = public_send(field_name)
        next unless document.is_a?(Document)

        block_errors = document.errors_by_block
        next if block_errors.empty?

        block_errors.each do |block_id, messages|
          messages.each do |msg|
            errors.add(field_name, "Block #{block_id}: #{msg}")
          end
        end
      end
    end
  end
end
