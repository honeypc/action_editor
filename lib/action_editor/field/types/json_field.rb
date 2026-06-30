# frozen_string_literal: true

require 'json'

module ActionEditor
  module Field
    module Types
      # Raw JSON field — stores any JSON-compatible structure.
      class JsonField < Base
        def type = :json

        def serialize(value)
          value
        end

        private

        def cast_value(value)
          case value
          when String
            JSON.parse(value)
          when Hash, Array
            value
          end
        rescue JSON::ParserError => e
          raise FieldCastError, "Invalid JSON for field :#{name}: #{e.message}"
        end
      end

      Field::Registry.register(:json, JsonField)
    end
  end
end
