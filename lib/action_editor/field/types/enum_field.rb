# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      # Enum field restricts the value to a defined set.
      # Specify values with `values: %i[left center right]`
      class EnumField < Base
        def type = :enum

        private

        def cast_value(value)
          value.to_s
        end

        def validate_value(value, errors)
          allowed = Array(options[:values]).map(&:to_s)
          return if allowed.empty? || allowed.include?(value.to_s)

          (errors[name] ||= []) << "must be one of: #{allowed.join(', ')}"
        end
      end

      Field::Registry.register(:enum, EnumField)
    end
  end
end
