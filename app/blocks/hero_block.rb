# frozen_string_literal: true

# A full hero/banner section block.
class HeroBlock < ActionEditor::Block::Base
  field :title,      :string, required: true
  field :subtitle,   :rich_text
  field :image,      :image
  field :cta_text,   :string
  field :cta_url,    :url
  field :cta_text_2, :string
  field :cta_url_2,  :url
  field :align,      :enum,      values: %w[left center right], default: 'center'
  field :theme,      :enum,      values: %w[light dark], default: 'light'
  field :overlay,    :boolean,   default: false

  validates :title, presence: true

  def search_text
    [title, subtitle&.to_plain_text, cta_text].compact.join(' ')
  end
end

ActionEditor.register HeroBlock
