# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      # Repeater stores an array of uniform objects (e.g. FAQ items, feature rows).
      # The item schema is defined via `item_schema:` option.
      class RepeaterField < Base
        def type = :repeater

        def serialize(value)
          Array(value)
        end

        private

        def cast_value(value)
          Array(value).map { |item| item.is_a?(Hash) ? item.transform_keys(&:to_s) : item }
        end

        def validate_value(value, errors)
          min = options[:min_items]
          max = options[:max_items]
          count = Array(value).size

          (errors[name] ||= []) << "must have at least #{min} item(s)" if min && count < min

          return unless max && count > max

          (errors[name] ||= []) << "must have at most #{max} item(s)"
        end
      end

      Field::Registry.register(:repeater, RepeaterField)
    end
  end
end
