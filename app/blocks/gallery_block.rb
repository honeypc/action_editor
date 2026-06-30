# frozen_string_literal: true

# A gallery block containing an ordered set of images.
class GalleryBlock < ActionEditor::Block::Base
  field :images,  :gallery, required: true
  field :columns, :integer, default: 3
  field :caption, :string

  validates :images, presence: true

  def search_text
    captions = Array(images).filter_map { |img| img['caption'] || img['alt'] }
    captions.join(' ')
  end
end

ActionEditor.register GalleryBlock
