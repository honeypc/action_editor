# frozen_string_literal: true

# A features list block — repeating feature items with icon, title, and description.
class FeatureBlock < ActionEditor::Block::Base
  field :heading,  :string
  field :features, :repeater, min_items: 1

  # Each feature item: { icon, title, description, link }

  def search_text
    texts = [heading]
    Array(features).each do |item|
      texts << item['title']
      texts << item['description']
    end
    texts.compact.join(' ')
  end
end

ActionEditor.register FeatureBlock
