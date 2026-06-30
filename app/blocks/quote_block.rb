# frozen_string_literal: true

# A blockquote with optional citation.
class QuoteBlock < ActionEditor::Block::Base
  field :content,   :rich_text, required: true
  field :citation,  :string
  field :cite_url,  :url

  validates :content, presence: true

  def search_text
    [content&.to_plain_text, citation].compact.join(' ')
  end
end

ActionEditor.register QuoteBlock
