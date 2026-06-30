# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      # Represents an ordered list of image references.
      class GalleryField < Base
        def type = :gallery

        def serialize(value)
          Array(value).map do |img|
            img.is_a?(Hash) ? img.slice('url', 'signed_id', 'alt', 'caption') : { 'url' => img.to_s }
          end
        end

        private

        def cast_value(value)
          Array(value).map do |img|
            case img
            when Hash   then img.transform_keys(&:to_s)
            when String then { 'url' => img }
            end
          end.compact
        end
      end

      Field::Registry.register(:gallery, GalleryField)
    end
  end
end
