# frozen_string_literal: true

# A Markdown content block. Rendered to HTML via commonmarker.
class MarkdownBlock < ActionEditor::Block::Base
  field :content, :text, required: true

  validates :content, presence: true

  def search_text
    # Strip markdown syntax for indexing
    content.to_s
           .gsub(/\[([^\]]+)\]\([^)]+\)/, '\1') # links
           .gsub(/[#*_`~>|]/, '') # markers
           .squeeze(' ')
           .strip
  end
end

ActionEditor.register MarkdownBlock
