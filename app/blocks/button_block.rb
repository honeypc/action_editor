# frozen_string_literal: true

# A call-to-action button block.
class ButtonBlock < ActionEditor::Block::Base
  field :text,    :string, required: true
  field :url,     :url,    required: true
  field :variant, :enum,   values: %w[primary secondary outline ghost link], default: 'primary'
  field :size,    :enum,   values: %w[sm md lg xl], default: 'md'
  field :target,  :enum,   values: %w[_self _blank], default: '_self'
  field :icon,    :string
  field :align,   :enum, values: %w[left center right], default: 'left'

  validates :text, :url, presence: true

  def search_text
    text.to_s
  end
end

ActionEditor.register ButtonBlock
