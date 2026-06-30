# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      # Relation field stores a reference to another ActiveRecord record.
      # Serialized as { "type": "ClassName", "id": 42 }.
      class RelationField < Base
        def type = :relation

        def serialize(value)
          case value
          when Hash then value.slice('type', 'id')
          when Array then value.map { |v| v.is_a?(Hash) ? v.slice('type', 'id') : nil }.compact
          end
        end

        private

        def cast_value(value)
          case value
          when Hash  then value.transform_keys(&:to_s)
          when Array then value.map { |v| v.is_a?(Hash) ? v.transform_keys(&:to_s) : nil }.compact
          end
        end
      end

      Field::Registry.register(:relation, RelationField)
    end
  end
end
