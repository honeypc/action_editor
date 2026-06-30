# frozen_string_literal: true

module ActionEditor
  module Versioning
    # Represents a schema version number for a Document.
    class Version
      include Comparable

      attr_reader :number

      # @param number [Integer]
      def initialize(number)
        @number = number.to_i
      end

      def <=>(other)
        number <=> other.number
      end

      def to_i
        number
      end

      def to_s
        "v#{number}"
      end

      def inspect
        "#<ActionEditor::Versioning::Version #{self}>"
      end
    end
  end
end
