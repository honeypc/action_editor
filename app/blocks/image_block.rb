# frozen_string_literal: true

# A single image block.
class ImageBlock < ActionEditor::Block::Base
  field :image,   :image, required: true
  field :alt,     :string
  field :caption, :string
  field :link,    :url
  field :width,   :integer
  field :height,  :integer

  validates :image, presence: true

  def search_text
    [alt, caption].compact.join(' ')
  end
end

ActionEditor.register ImageBlock
