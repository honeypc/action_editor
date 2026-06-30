# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      class EmailField < Base
        EMAIL_PATTERN = /\A[^@\s]+@[^@\s]+\.[^@\s]+\z/

        def type = :email

        private

        def cast_value(value)
          value.to_s.strip.downcase
        end

        def validate_value(value, errors)
          return if value.match?(EMAIL_PATTERN)

          (errors[name] ||= []) << 'must be a valid email address'
        end
      end

      Field::Registry.register(:email, EmailField)
    end
  end
end
