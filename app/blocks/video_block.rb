# frozen_string_literal: true

# A video embed block supporting YouTube, Vimeo, and direct file URLs.
class VideoBlock < ActionEditor::Block::Base
  PROVIDERS = %w[youtube vimeo direct].freeze

  field :url,      :url,    required: true
  field :provider, :enum,   values: PROVIDERS, default: 'direct'
  field :caption,  :string
  field :poster,   :image
  field :autoplay, :boolean, default: false
  field :loop,     :boolean, default: false
  field :muted,    :boolean, default: true

  validates :url, presence: true

  def search_text
    caption.to_s
  end
end

ActionEditor.register VideoBlock
