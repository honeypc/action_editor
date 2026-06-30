# frozen_string_literal: true

# A raw HTML block. Sanitized before rendering.
class HtmlBlock < ActionEditor::Block::Base
  field :html, :text, required: true

  validates :html, presence: true

  def search_text
    # Strip tags for indexing
    html.to_s.gsub(/<[^>]+>/, ' ').squeeze(' ').strip
  end
end

ActionEditor.register HtmlBlock
