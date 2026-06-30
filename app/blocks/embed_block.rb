# frozen_string_literal: true

# An oEmbed / iframe embed block for external content.
class EmbedBlock < ActionEditor::Block::Base
  PROVIDERS = %w[youtube vimeo twitter instagram spotify soundcloud codepen generic].freeze

  field :url,         :url,     required: true
  field :provider,    :enum,    values: PROVIDERS, default: 'generic'
  field :caption,     :string
  field :html,        :text # raw oEmbed HTML (cached)
  field :width,       :integer
  field :height,      :integer
  field :aspect,      :enum, values: %w[16_9 4_3 1_1 free], default: '16_9'

  validates :url, presence: true

  def search_text
    caption.to_s
  end
end

ActionEditor.register EmbedBlock
