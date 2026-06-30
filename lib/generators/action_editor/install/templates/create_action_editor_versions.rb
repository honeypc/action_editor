# frozen_string_literal: true

class CreateActionEditorVersions < ActiveRecord::Migration[8.0]
  def change
    create_table :action_editor_versions do |t|
      t.references :record, polymorphic: true, null: false, index: true
      t.string  :field_name, null: false
      t.integer :version_number, null: false, default: 1
      t.jsonb   :document, null: false, default: {}
      t.string  :event, null: false, default: 'update' # create | update | destroy
      t.string  :whodunnit # optional: who made the change

      t.timestamps
    end

    add_index :action_editor_versions, %i[record_type record_id field_name version_number],
              unique: true,
              name: 'idx_ae_versions_unique'
  end
end
