# frozen_string_literal: true

module ActionEditor
  class Document
    # An ordered, typed collection of block instances.
    #
    # @example
    #   collection = ActionEditor::Document::BlockCollection.new
    #   collection.add(HeadingBlock.new(text: "Hello"))
    #   collection.add(ParagraphBlock.new(content: ...))
    #   collection.render(context: view_context)
    class BlockCollection
      include Enumerable

      # @return [Array<ActionEditor::Block::Base>]
      attr_reader :blocks

      def initialize(blocks = [])
        @blocks = blocks.dup
      end

      # Add a block to the end of the collection.
      #
      # @param block [ActionEditor::Block::Base]
      # @return [self]
      def add(block)
        @blocks << block
        self
      end

      alias << add
      alias push add

      # Insert a block at a specific position.
      #
      # @param index [Integer]
      # @param block [ActionEditor::Block::Base]
      # @return [self]
      def insert(index, block)
        @blocks.insert(index, block)
        self
      end

      # Remove a block by instance or by id.
      #
      # @param block_or_id [ActionEditor::Block::Base, String]
      # @return [ActionEditor::Block::Base, nil]
      def remove(block_or_id)
        case block_or_id
        when String
          idx = @blocks.index { |b| b.block_id == block_or_id }
          idx ? @blocks.delete_at(idx) : nil
        else
          @blocks.delete(block_or_id)
        end
      end

      # Move a block from one index to another.
      #
      # @param from [Integer]
      # @param to   [Integer]
      # @return [self]
      def move(from, to)
        block = @blocks.delete_at(from)
        @blocks.insert(to, block)
        self
      end

      # Find blocks by type.
      #
      # @param type [Symbol, String]
      # @return [Array<ActionEditor::Block::Base>]
      def find_by_type(type)
        @blocks.select { |b| b.class.block_type == type.to_sym }
      end

      # Find a block by id.
      #
      # @param id [String]
      # @return [ActionEditor::Block::Base, nil]
      def find_by_id(id)
        @blocks.find { |b| b.block_id == id }
      end

      # Serialize all blocks to an array of hashes.
      #
      # @return [Array<Hash>]
      def to_a_serialized
        @blocks.map(&:to_h)
      end

      # @return [Integer]
      delegate :size, to: :@blocks

      alias count size
      alias length size

      # @return [Boolean]
      delegate :empty?, to: :@blocks

      # Enumerable support
      def each(&)
        @blocks.each(&)
      end

      # Aggregate search text from all blocks.
      #
      # @return [String]
      def search_text
        @blocks.filter_map(&:search_text).join(' ').squeeze(' ').strip
      end

      # Validate all blocks.
      #
      # @return [Hash{String=>Array<String>}] block_id => error messages
      def validate_all
        errors = {}
        @blocks.each do |block|
          errors[block.block_id] = block.errors.full_messages unless block.valid?
        end
        errors
      end

      def ==(other)
        other.is_a?(BlockCollection) && other.blocks == @blocks
      end
    end
  end
end
