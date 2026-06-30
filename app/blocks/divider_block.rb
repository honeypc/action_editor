# frozen_string_literal: true

# A horizontal divider / spacer block.
class DividerBlock < ActionEditor::Block::Base
  field :style,  :enum,    values: %w[solid dashed dotted double none], default: 'solid'
  field :width,  :integer, default: 100  # percent
  field :height, :integer, default: 1    # px (border thickness)
  field :color,  :color,   default: '#e5e7eb'
  field :spacing, :enum,   values: %w[sm md lg xl], default: 'md'

  def search_text
    ''
  end
end

ActionEditor.register DividerBlock
