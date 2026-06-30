# frozen_string_literal: true

# A container block that holds nested blocks in one or more columns.
# This enables multi-column layouts and nested content.
class ContainerBlock < ActionEditor::Block::Base
  field :columns, :integer, default: 1
  field :gap,     :enum,    values: %w[none sm md lg xl], default: 'md'
  field :align,   :enum,    values: %w[top center bottom stretch], default: 'stretch'
  field :blocks,  :json # Array of column arrays, each containing serialized blocks

  # Nested blocks are stored as JSON arrays; the document reconstructs them.
  # Format: [[block_hash, ...], [block_hash, ...]]

  def nested_block_collections
    return [] unless blocks.is_a?(Array)

    blocks.map do |column_blocks|
      column = ActionEditor::Document::BlockCollection.new
      Array(column_blocks).each do |block_hash|
        block_class = ActionEditor.registry.find(block_hash['type'])
        next unless block_class

        column.add(block_class.from_h(block_hash))
      end
      column
    end
  end

  def search_text
    nested_block_collections.flat_map(&:blocks).filter_map(&:search_text).join(' ')
  end
end

ActionEditor.register ContainerBlock
