# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      # A single arbitrary Hash/Object value.
      class ObjectField < Base
        def type = :object

        def serialize(value)
          value.is_a?(Hash) ? value : nil
        end

        private

        def cast_value(value)
          value.is_a?(Hash) ? value.transform_keys(&:to_s) : nil
        end
      end

      Field::Registry.register(:object, ObjectField)
    end
  end
end
