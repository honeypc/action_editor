# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      class StringField < Base
        def type = :string

        private

        def cast_value(value)
          value.to_s
        end

        def validate_value(value, errors)
          max = options[:max_length]
          min = options[:min_length]

          (errors[name] ||= []) << "is too long (maximum #{max} characters)" if max && value.length > max

          return unless min && value.length < min

          (errors[name] ||= []) << "is too short (minimum #{min} characters)"
        end
      end

      Field::Registry.register(:string, StringField)
    end
  end
end
