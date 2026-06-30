# frozen_string_literal: true

module ActionEditor
  module Search
    # Background job that updates a search index after a document is saved.
    # Delegates to the model's configured search backend.
    #
    # Enqueue this job from an ActiveRecord callback:
    #   after_commit :enqueue_search_index_job
    #
    #   def enqueue_search_index_job
    #     ActionEditor::Search::IndexJob.perform_later(self.class.name, id)
    #   end
    class IndexJob < ActiveJob::Base # rubocop:disable Rails/ApplicationJob
      queue_as :default

      # @param model_class_name [String]
      # @param record_id        [Integer, String]
      def perform(model_class_name, record_id)
        model_class = model_class_name.constantize
        record      = model_class.find(record_id)

        ActionEditor.configuration.action_editor_fields&.each do |field_name|
          document = record.public_send(field_name)
          next unless document.is_a?(ActionEditor::Document)

          search_text = ActionEditor::Search::Extractor.new.extract_normalized(document)

          # Update the model's search_text column if it exists
          record.update_column(:search_text, search_text) if record.class.column_names.include?('search_text')

          # Emit notification for custom search backend integration
          ActiveSupport::Notifications.instrument(
            'action_editor.search_index',
            model_class: model_class_name,
            record_id: record_id,
            field: field_name,
            search_text: search_text
          )
        end
      end
    end
  end
end
