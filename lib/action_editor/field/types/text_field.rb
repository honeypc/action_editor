# frozen_string_literal: true

module ActionEditor
  module Field
    module Types
      class TextField < Base
        def type = :text

        private

        def cast_value(value)
          value.to_s
        end
      end

      Field::Registry.register(:text, TextField)
    end
  end
end
