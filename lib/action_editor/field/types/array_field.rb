# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      # An ordered array of scalar values.
      class ArrayField < Base
        def type = :array

        def serialize(value)
          Array(value)
        end

        private

        def cast_value(value)
          Array(value)
        end
      end

      Field::Registry.register(:array, ArrayField)
    end
  end
end
