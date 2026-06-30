# frozen_string_literal: true

require 'time'

module ActionEditor
  module Field
    module Types
      class DatetimeField < Base
        def type = :datetime

        def serialize(value)
          value&.iso8601
        end

        private

        def cast_value(value)
          case value
          when Time, DateTime then value
          when String         then Time.zone.parse(value)
          else raise FieldCastError, "Cannot cast #{value.inspect} to DateTime for field :#{name}"
          end
        rescue ArgumentError => e
          raise FieldCastError, "Invalid datetime format for field :#{name}: #{e.message}"
        end
      end

      Field::Registry.register(:datetime, DatetimeField)
    end
  end
end
