# frozen_string_literal: true

# A syntax-highlighted code block.
class CodeBlock < ActionEditor::Block::Base
  field :code,     :text,   required: true
  field :language, :string, default: 'plaintext'
  field :filename, :string
  field :highlight_lines, :array # e.g. [1, 3, 5]
  field :show_line_numbers, :boolean, default: true
  field :theme,    :enum,   values: %w[github monokai dracula solarized], default: 'github'

  validates :code, presence: true

  def search_text
    [filename, code].compact.join(' ')
  end
end

ActionEditor.register CodeBlock
