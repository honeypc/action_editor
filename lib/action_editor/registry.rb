# frozen_string_literal: true

require 'monitor'

module ActionEditor
  # Thread-safe registry for block classes.
  #
  # Blocks are registered either automatically (via autoload in the engine)
  # or explicitly with ActionEditor.register.
  #
  # @example
  #   ActionEditor.register HeroBlock
  #   ActionEditor::Registry.find(:hero)  # => HeroBlock
  class Registry
    include MonitorMixin

    def initialize
      super
      @blocks = {}
    end

    # Register a block class.
    #
    # @param block_class [Class] must inherit from ActionEditor::Block::Base
    # @raise [ArgumentError] if block_class does not respond to .block_type
    # @return [Class] the registered block class
    def register(block_class)
      unless block_class.respond_to?(:block_type)
        raise ArgumentError,
              "#{block_class} must respond to .block_type. Does it inherit from ActionEditor::Block::Base?"
      end

      type = block_class.block_type.to_sym

      synchronize do
        if @blocks.key?(type)
          warn "[ActionEditor] Re-registering block type :#{type} (#{block_class} replaces #{@blocks[type]})"
        end
        @blocks[type] = block_class
      end

      block_class
    end

    # Find a block class by type symbol or string.
    #
    # @param type [Symbol, String]
    # @return [Class, nil]
    def find(type)
      @blocks[type.to_sym]
    end

    # Find a block class by type, raising if not found.
    #
    # @param type [Symbol, String]
    # @raise [ActionEditor::UnknownBlockTypeError]
    # @return [Class]
    def find!(type)
      find(type) || raise(
        ActionEditor::UnknownBlockTypeError,
        "No block registered for type :#{type}. " \
        "Registered types: #{@blocks.keys.map { |k| ":#{k}" }.join(', ')}"
      )
    end

    # @return [Array<Class>] all registered block classes
    def all
      @blocks.values.dup
    end

    # @return [Array<Symbol>] all registered block type symbols
    def types
      @blocks.keys.dup
    end

    # @return [Boolean] whether a type is registered
    def registered?(type)
      @blocks.key?(type.to_sym)
    end

    # Remove all registrations. Primarily for testing.
    def reset!
      synchronize { @blocks.clear }
    end

    # @return [Integer] number of registered block types
    delegate :size, to: :@blocks

    alias count size
  end
end
