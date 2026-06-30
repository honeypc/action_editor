# frozen_string_literal: true

module ActionEditor
  module Field
    # Abstract base class for all field types.
    #
    # A field knows how to:
    #   - cast a raw value to its native Ruby type
    #   - validate a value and populate an errors hash
    #   - serialize a value to a JSON-compatible primitive
    #   - deserialize from a JSON-compatible primitive
    #
    # @abstract
    class Base
      attr_reader :name, :options

      # @param name [Symbol, String] field name
      # @param options [Hash] field-specific options (required:, default:, etc.)
      def initialize(name, **options)
        @name    = name.to_sym
        @options = options.freeze
      end

      # The Ruby type symbol for this field (e.g. :string, :integer).
      # Subclasses must override.
      #
      # @return [Symbol]
      def type
        raise NotImplementedError, "#{self.class} must implement #type"
      end

      # Cast a raw value (from JSON) to the native Ruby type.
      # Returns nil for nil input by default.
      #
      # @param value [Object]
      # @return [Object]
      def cast(value)
        return options[:default] if value.nil? && options.key?(:default)

        value.nil? ? nil : cast_value(value)
      end

      # Serialize the cast value to a JSON-compatible primitive.
      #
      # @param value [Object] already-cast value
      # @return [Object]
      def serialize(value)
        value
      end

      # Deserialize from a JSON-compatible primitive (alias for cast).
      #
      # @param value [Object]
      # @return [Object]
      def deserialize(value)
        cast(value)
      end

      # Validate the cast value and add messages to errors.
      #
      # @param value [Object] cast value
      # @param errors [Hash{Symbol=>Array<String>}]
      # @return [void]
      def validate(value, errors)
        (errors[name] ||= []) << "can't be blank" if options[:required] && blank?(value)

        validate_value(value, errors) unless blank?(value)
      end

      # Whether this field is required.
      #
      # @return [Boolean]
      def required?
        !!options[:required]
      end

      # Human-readable label (defaults to titleized field name).
      #
      # @return [String]
      def label
        options[:label] || name.to_s.tr('_', ' ').capitalize
      end

      # @return [String]
      def to_s
        "#<#{self.class.name} name=:#{name} type=:#{type}>"
      end

      private

      # Subclasses implement actual casting logic here.
      def cast_value(value)
        value
      end

      # Subclasses implement extra validations here.
      def validate_value(value, errors); end

      def blank?(value)
        value.nil? || (value.respond_to?(:empty?) && value.empty?)
      end
    end
  end
end
