# frozen_string_literal: true

# A heading block supporting levels h1–h6.
class HeadingBlock < ActionEditor::Block::Base
  LEVELS = %w[h1 h2 h3 h4 h5 h6].freeze

  field :text,  :string, required: true
  field :level, :enum,   values: LEVELS, default: 'h2'
  field :anchor, :string

  validates :text, presence: true

  def search_text
    text.to_s
  end
end

ActionEditor.register HeadingBlock
