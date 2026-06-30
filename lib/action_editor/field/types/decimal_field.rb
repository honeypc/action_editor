# frozen_string_literal: true

require 'bigdecimal'
require 'bigdecimal/util'

module ActionEditor
  module Field
    module Types
      class DecimalField < Base
        def type = :decimal

        def serialize(value)
          value&.to_s('F')
        end

        private

        def cast_value(value)
          value.to_d
        rescue ArgumentError, TypeError
          raise FieldCastError, "Cannot cast #{value.inspect} to Decimal for field :#{name}"
        end
      end

      Field::Registry.register(:decimal, DecimalField)
    end
  end
end
