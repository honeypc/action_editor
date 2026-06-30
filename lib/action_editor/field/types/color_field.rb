# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      class ColorField < Base
        HEX_PATTERN = /\A#([0-9A-Fa-f]{3}|[0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})\z/

        def type = :color

        private

        def cast_value(value)
          value.to_s.strip
        end

        def validate_value(value, errors)
          return if value.match?(HEX_PATTERN)

          (errors[name] ||= []) << 'must be a valid hex color (e.g. #fff or #ffffff)'
        end
      end

      Field::Registry.register(:color, ColorField)
    end
  end
end
