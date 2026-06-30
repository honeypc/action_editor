# frozen_string_literal: true

module ActionEditor
  # Raised when an unknown block type is encountered.
  class UnknownBlockTypeError < StandardError; end

  # Raised when a document cannot be deserialized.
  class DeserializationError < StandardError; end

  # Raised when an adapter receives an unrecognized payload format.
  class AdapterError < StandardError; end

  # Raised during schema version migration when a path is unavailable.
  class MigrationError < StandardError; end

  # Raised when a block field fails type casting.
  class FieldCastError < StandardError; end

  # Raised when a block field has an invalid value.
  class FieldValidationError < StandardError; end

  # Raised when an upload fails validation.
  class UploadValidationError < StandardError; end
end
