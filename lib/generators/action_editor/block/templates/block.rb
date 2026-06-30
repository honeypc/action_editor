# frozen_string_literal: true

class <%= class_name %>Block < ActionEditor::Block::Base
<% parsed_fields.each do |field| %>
  field :<%= field[:name] %>, :<%= field[:type] %>
<% end %>
<% if parsed_fields.empty? %>
  # field :title, :string, required: true
  # field :content, :rich_text
  # field :image, :image
<% end %>

  validates :<%= parsed_fields.first&.fetch(:name, 'title') %>, presence: true

  def search_text
    # Return the text content of this block for search indexing
    <%= parsed_fields.select { |f| %w[string text rich_text].include?(f[:type]) }
                     .map { |f| f[:type] == 'rich_text' ? "#{f[:name]}&.to_plain_text.to_s" : "#{f[:name]}.to_s" }
                     .join(' + " " + ') || '""' %>
  end
end

ActionEditor.register <%= class_name %>Block
