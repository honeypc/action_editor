# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      class IntegerField < Base
        def type = :integer

        private

        def cast_value(value)
          Integer(value)
        rescue ArgumentError, TypeError
          raise FieldCastError, "Cannot cast #{value.inspect} to Integer for field :#{name}"
        end

        def validate_value(value, errors)
          min = options[:min]
          max = options[:max]
          (errors[name] ||= []) << "must be at least #{min}" if min && value < min
          (errors[name] ||= []) << "must be at most #{max}" if max && value > max
        end
      end

      Field::Registry.register(:integer, IntegerField)
    end
  end
end
