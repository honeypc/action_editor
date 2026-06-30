# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      # Represents a single image reference.
      # Stores either an Active Storage signed_id or a plain URL.
      class ImageField < Base
        def type = :image

        def serialize(value)
          return nil unless value.is_a?(Hash)

          value.slice('url', 'signed_id', 'alt', 'width', 'height', 'caption')
        end

        private

        def cast_value(value)
          case value
          when Hash   then value.transform_keys(&:to_s)
          when String then { 'url' => value }
          end
        end
      end

      Field::Registry.register(:image, ImageField)
    end
  end
end
