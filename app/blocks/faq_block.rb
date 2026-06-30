# frozen_string_literal: true

# An FAQ accordion block with repeating question/answer pairs.
class FaqBlock < ActionEditor::Block::Base
  field :heading, :string
  field :items,   :repeater, min_items: 1

  # Each item: { question, answer (rich text as string) }

  def search_text
    texts = [heading]
    Array(items).each do |item|
      texts << item['question']
      texts << item['answer']
    end
    texts.compact.join(' ')
  end
end

ActionEditor.register FaqBlock
