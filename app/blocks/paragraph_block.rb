# frozen_string_literal: true

# A simple paragraph block.
class ParagraphBlock < ActionEditor::Block::Base
  field :content, :rich_text, required: true

  def search_text
    content&.to_plain_text.to_s
  end
end

ActionEditor.register ParagraphBlock
