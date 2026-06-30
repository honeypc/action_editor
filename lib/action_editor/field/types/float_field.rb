# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      class FloatField < Base
        def type = :float

        private

        def cast_value(value)
          Float(value)
        rescue ArgumentError, TypeError
          raise FieldCastError, "Cannot cast #{value.inspect} to Float for field :#{name}"
        end
      end

      Field::Registry.register(:float, FloatField)
    end
  end
end
