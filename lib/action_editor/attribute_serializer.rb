# frozen_string_literal: true

module ActionEditor
  # ActiveRecord type for serializing/deserializing Document objects
  # to/from JSONB (PostgreSQL) or TEXT (others).
  #
  # Registered as :action_editor_document type.
  # This class is only defined when ActiveRecord is available.
  if defined?(ActiveRecord)
    class AttributeSerializer < ActiveRecord::Type::Value
      def type
        :jsonb
      end

      # Cast from DB → Document
      def deserialize(value)
        return Document.empty if value.nil? || value == ''

        data = case value
               when String then JSON.parse(value)
               when Hash   then value
               else return Document.empty
               end

        Document.from_h(data)
      rescue JSON::ParserError => e
        raise DeserializationError, "Failed to parse ActionEditor document: #{e.message}"
      end

      # Cast from Ruby → Document (called when assigning to the attribute)
      def cast(value)
        case value
        when Document then value
        when Hash     then Document.from_h(value)
        when String   then deserialize(value)
        when NilClass then Document.empty
        else
          Document.empty
        end
      end

      # Serialize Document → storable value (Hash for JSONB, String for TEXT)
      def serialize(value)
        case value
        when Document then value.to_h
        when Hash     then value
        when NilClass then nil
        else value
        end
      end

      # Two documents are equal if their serialized form is equal.
      def changed_in_place?(raw_old_value, new_value)
        serialize(cast(raw_old_value)) != serialize(new_value)
      end

      private

      def decode(value)
        value.is_a?(String) ? JSON.parse(value) : value
      end
    end
  end
end
