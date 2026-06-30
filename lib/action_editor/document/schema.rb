# frozen_string_literal: true

module ActionEditor
  class Document
    # DocumentSchema defines which block types are allowed in a document
    # and any constraints (required, max count, nesting rules).
    #
    # @example
    #   class BlogSchema < ActionEditor::Document::Schema
    #     allow :paragraph, :heading, :image, :code, :quote
    #     require_block :heading, min: 1
    #   end
    class Schema
      class << self
        # @return [Array<Symbol>] allowed block types (empty = all registered)
        def allowed_types
          @allowed_types ||= []
        end

        # @return [Hash{Symbol=>Hash}] block constraints
        def constraints
          @constraints ||= {}
        end

        # Allow one or more block types.
        #
        # @param types [Array<Symbol>]
        def allow(*types)
          allowed_types.concat(types.map(&:to_sym))
        end

        # Require a block type with optional min/max count.
        #
        # @param type    [Symbol]
        # @param min     [Integer]
        # @param max     [Integer, nil]
        def require_block(type, min: 1, max: nil)
          constraints[type.to_sym] = { min: min, max: max }
        end

        # Check whether a block type is allowed.
        #
        # @param type [Symbol]
        # @return [Boolean]
        def allows?(type)
          allowed_types.empty? || allowed_types.include?(type.to_sym)
        end

        # Validate a BlockCollection against this schema.
        #
        # @param collection [BlockCollection]
        # @return [Array<String>] errors (empty = valid)
        def validate(collection)
          errors = []

          # Check each block type is allowed
          collection.blocks.each do |block|
            unless allows?(block.class.block_type)
              errors << "Block type :#{block.class.block_type} is not allowed by this schema"
            end
          end

          # Check constraints
          type_counts = collection.blocks.group_by { |b| b.class.block_type }
                                         .transform_values(&:size)

          constraints.each do |type, rules|
            count = type_counts[type] || 0
            errors << "Must have at least #{rules[:min]} #{type} block(s)" if rules[:min] && count < rules[:min]
            errors << "Must have at most #{rules[:max]} #{type} block(s)" if rules[:max] && count > rules[:max]
          end

          errors
        end
      end
    end
  end
end
