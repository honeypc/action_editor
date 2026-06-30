# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      class BooleanField < Base
        TRUE_VALUES  = [true, 1, '1', 't', 'T', 'true', 'TRUE', 'on', 'ON', 'yes', 'YES'].freeze
        FALSE_VALUES = [false, 0, '0', 'f', 'F', 'false', 'FALSE', 'off', 'OFF', 'no', 'NO'].freeze

        def type = :boolean

        private

        def cast_value(value)
          return true  if TRUE_VALUES.include?(value)
          return false if FALSE_VALUES.include?(value)

          raise FieldCastError, "Cannot cast #{value.inspect} to Boolean for field :#{name}"
        end
      end

      Field::Registry.register(:boolean, BooleanField)
    end
  end
end
