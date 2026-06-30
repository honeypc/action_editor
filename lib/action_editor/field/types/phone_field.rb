# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      class PhoneField < Base
        def type = :phone

        private

        def cast_value(value)
          value.to_s.strip
        end
      end

      Field::Registry.register(:phone, PhoneField)
    end
  end
end
