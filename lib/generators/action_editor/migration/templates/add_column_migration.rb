# frozen_string_literal: true

class Add<%= column_name.camelize %>To<%= table_name.camelize %> < ActiveRecord::Migration[8.0]
  def change
    add_column :<%= table_name %>, :<%= column_name %>, :jsonb, null: false, default: {}

    # Add a GIN index for efficient JSONB querying (PostgreSQL)
    add_index :<%= table_name %>, :<%= column_name %>, using: :gin, name: "idx_<%= table_name %>_<%= column_name %>_gin"
  end
end
