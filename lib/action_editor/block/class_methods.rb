# frozen_string_literal: true

module ActionEditor
  module Block
    # Provides the class-level `field` DSL macro and class-level metadata.
    # Extend into Block::Base via `extend ClassMethods`.
    module ClassMethods
      # @return [Symbol] the unique type identifier for this block
      def block_type
        @block_type ||= name.to_s
                            .demodulize
                            .sub(/Block\z/, '')
                            .underscore
                            .to_sym
      end

      # Override the auto-derived block_type.
      #
      # @param value [Symbol]
      def block_type=(value)
        @block_type = value.to_sym
      end

      # @return [Integer] schema version for this block class
      def schema_version
        @schema_version ||= 1
      end

      # Set the schema version.
      #
      # @param value [Integer]
      def schema_version=(value)
        @schema_version = value
      end

      # DSL macro — declare a field on this block.
      #
      # @param name    [Symbol]        field name
      # @param type    [Symbol]        field type (must be registered)
      # @param options [Hash]          field options (required:, default:, etc.)
      # @return [ActionEditor::Field::Base]
      def field(name, type, **)
        field_obj = ActionEditor::Field::Registry.build(type, name, **)
        field_definitions << field_obj

        # Define accessor methods
        define_method(name)        { read_field(name) }
        define_method(:"#{name}=") { |v| write_field(name, field_obj.cast(v)) }

        field_obj
      end

      # @return [Array<ActionEditor::Field::Base>]
      def field_definitions
        @field_definitions ||= []
      end

      # Inherited field definitions are merged with the parent's.
      def inherited(subclass)
        super
        subclass.instance_variable_set(:@field_definitions, field_definitions.dup)
      end

      # @return [Hash{Symbol=>ActionEditor::Field::Base}]
      def fields
        field_definitions.index_by(&:name)
      end

      # Deserialize from a hash (delegates to Serialization::ClassMethods).
      #
      # @param hash [Hash]
      # @return [self]
      def from_h(hash)
        hash  = hash.transform_keys(&:to_s)
        data  = hash['data'] || {}
        block = new

        block.block_id = hash['id'] if hash['id']

        field_definitions.each do |f|
          block.write_field(f.name, f.cast(data[f.name.to_s]))
        end

        block
      end
    end
  end
end
