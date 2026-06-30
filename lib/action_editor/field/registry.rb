# frozen_string_literal: true

module ActionEditor
  module Field
    # Registry mapping type symbols to field classes.
    #
    # @example
    #   ActionEditor::Field::Registry.register(:my_type, MyTypeField)
    #   ActionEditor::Field::Registry.find(:my_type)  # => MyTypeField
    module Registry
      TYPES = {}.freeze

      class << self
        # @return [Hash{Symbol=>Class}]
        def types
          @types ||= {}
        end

        # Register a field class for a type symbol.
        #
        # @param type [Symbol]
        # @param field_class [Class]
        def register(type, field_class)
          types[type.to_sym] = field_class
        end

        # Find a field class by type symbol.
        #
        # @param type [Symbol, String]
        # @return [Class, nil]
        def find(type)
          types[type.to_sym]
        end

        # Find a field class or raise.
        #
        # @param type [Symbol, String]
        # @raise [ArgumentError]
        # @return [Class]
        def find!(type)
          find(type) || raise(
            ArgumentError,
            "Unknown field type :#{type}. Registered: #{types.keys.map { |k| ":#{k}" }.join(', ')}"
          )
        end

        # Build a field instance for a given type and name.
        #
        # @param type [Symbol]
        # @param name [Symbol]
        # @param options [Hash]
        # @return [ActionEditor::Field::Base]
        def build(type, name, **)
          field_class = find!(type)
          field_class.new(name, **)
        end

        # @return [Array<Symbol>]
        def registered_types
          types.keys
        end
      end
    end
  end
end
