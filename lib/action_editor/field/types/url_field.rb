# frozen_string_literal: true

require 'uri'

module ActionEditor
  module Field
    module Types
      class UrlField < Base
        SCHEMES = %w[http https].freeze

        def type = :url

        private

        def cast_value(value)
          value.to_s.strip
        end

        def validate_value(value, errors)
          uri = URI.parse(value)
          (errors[name] ||= []) << 'must be a valid HTTP/HTTPS URL' unless SCHEMES.include?(uri.scheme)
        rescue URI::InvalidURIError
          (errors[name] ||= []) << 'must be a valid URL'
        end
      end

      Field::Registry.register(:url, UrlField)
    end
  end
end
