# frozen_string_literal: true

require 'securerandom'

module ActionEditor
  module Block
    # Base class for all ActionEditor blocks.
    #
    # A block is a structured, typed unit of content (paragraph, image, hero, etc.)
    # It knows how to:
    #   - declare fields via DSL
    #   - validate its field values
    #   - serialize to/from Hash
    #   - render to HTML
    #   - contribute search_text
    #
    # @example
    #   class HeroBlock < ActionEditor::Block::Base
    #     field :title,    :string,    required: true
    #     field :subtitle, :rich_text
    #     field :image,    :image
    #     field :cta_text, :string
    #     field :cta_url,  :url
    #
    #     validates :title, presence: true
    #   end
    class Base
      extend  ClassMethods
      include Serialization
      include Rendering
      include Search

      include ActiveModel::Validations
      include ActiveModel::Conversion
      extend  ActiveModel::Naming

      # @return [String] unique identifier for this block instance
      attr_accessor :block_id

      # @return [Hash] raw field storage
      attr_reader :attributes

      def initialize(attributes = {})
        @block_id   = SecureRandom.uuid
        @attributes = {}

        self.class.field_definitions.each do |field|
          write_field(field.name, field.cast(nil))
        end

        attributes.each do |key, value|
          field_def = self.class.fields[key.to_sym]
          write_field(key.to_sym, field_def ? field_def.cast(value) : value)
        end
      end

      # Read a field value.
      #
      # @param name [Symbol]
      # @return [Object]
      def read_field(name)
        @attributes[name.to_sym]
      end

      # Write a field value (raw, already cast).
      #
      # @param name  [Symbol]
      # @param value [Object]
      def write_field(name, value)
        @attributes[name.to_sym] = value
      end

      # Validate all fields and run ActiveModel validations.
      #
      # @return [Boolean]
      def valid?(context = nil)
        errors.clear
        run_field_validations
        super
      end

      # @return [Boolean]
      def invalid?(context = nil)
        !valid?(context)
      end

      # @return [Boolean] required for ActiveModel::Conversion
      def persisted?
        false
      end

      # @return [String]
      def to_s
        "#<#{self.class.name} id=#{block_id} type=:#{self.class.block_type}>"
      end

      # @return [String]
      def inspect
        "#<#{self.class.name} id=#{block_id} type=:#{self.class.block_type} data=#{@attributes.inspect}>"
      end

      # Two blocks are equal when their type, id, and data match.
      def ==(other)
        other.is_a?(Block::Base) &&
          other.class.block_type == self.class.block_type &&
          other.block_id == block_id &&
          other.attributes == attributes
      end

      private

      def run_field_validations
        self.class.field_definitions.each do |field|
          field_errors = {}
          field.validate(read_field(field.name), field_errors)
          field_errors.each_value do |messages|
            messages.each { |msg| errors.add(field.name, msg) }
          end
        end
      end
    end
  end
end
