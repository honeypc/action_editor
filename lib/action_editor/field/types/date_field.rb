# frozen_string_literal: true

require 'date'

module ActionEditor
  module Field
    module Types
      class DateField < Base
        def type = :date

        def serialize(value)
          value&.iso8601
        end

        private

        def cast_value(value)
          case value
          when Date   then value
          when String then Date.parse(value)
          else raise FieldCastError, "Cannot cast #{value.inspect} to Date for field :#{name}"
          end
        rescue Date::Error => e
          raise FieldCastError, "Invalid date format for field :#{name}: #{e.message}"
        end
      end

      Field::Registry.register(:date, DateField)
    end
  end
end
