# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      # Represents any file attachment (images, documents, videos).
      class AttachmentField < Base
        def type = :attachment

        def serialize(value)
          return nil unless value.is_a?(Hash)

          value.slice('url', 'signed_id', 'filename', 'content_type', 'byte_size', 'metadata')
        end

        private

        def cast_value(value)
          case value
          when Hash   then value.transform_keys(&:to_s)
          when String then { 'signed_id' => value }
          end
        end
      end

      Field::Registry.register(:attachment, AttachmentField)
    end
  end
end
