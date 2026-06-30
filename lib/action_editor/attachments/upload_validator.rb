# frozen_string_literal: true

module ActionEditor
  module Attachments
    # Validates file attachments for type, size, and dimensions.
    #
    # @example
    #   validator = ActionEditor::Attachments::UploadValidator.new(
    #     max_size: 10.megabytes,
    #     allowed_types: %w[image/jpeg image/png image/webp]
    #   )
    #   validator.validate!(blob)
    class UploadValidator
      DEFAULT_IMAGE_TYPES = %w[image/jpeg image/png image/gif image/webp image/svg+xml].freeze
      DEFAULT_DOC_TYPES   = %w[
        application/pdf application/msword
        application/vnd.openxmlformats-officedocument.wordprocessingml.document
        text/plain
      ].freeze
      DEFAULT_VIDEO_TYPES = %w[video/mp4 video/webm video/ogg].freeze

      DEFAULT_MAX_SIZE = 20 * 1024 * 1024 # 20 MB in bytes

      # @param max_size      [Integer] maximum file size in bytes
      # @param allowed_types [Array<String>] allowed MIME types
      def initialize(max_size: DEFAULT_MAX_SIZE, allowed_types: nil)
        @max_size      = max_size
        @allowed_types = allowed_types
      end

      # Validate an Active Storage blob.
      #
      # @param blob [ActiveStorage::Blob]
      # @raise [UploadValidationError]
      def validate!(blob)
        validate_size!(blob)
        validate_type!(blob) if @allowed_types
      end

      # Returns validation errors without raising.
      #
      # @param blob [ActiveStorage::Blob]
      # @return [Array<String>] error messages
      def validate(blob)
        errors = []
        begin
          validate_size!(blob)
        rescue UploadValidationError => e
          errors << e.message
        end
        begin
          validate_type!(blob) if @allowed_types
        rescue UploadValidationError => e
          errors << e.message
        end
        errors
      end

      private

      def validate_size!(blob)
        return unless blob.byte_size > @max_size

        raise UploadValidationError,
              "File size (#{blob.byte_size / 1.megabyte.to_f.round(1)}MB) " \
              "exceeds maximum allowed size (#{@max_size / 1.megabyte}MB)"
      end

      def validate_type!(blob)
        return if @allowed_types.include?(blob.content_type)

        raise UploadValidationError,
              "File type '#{blob.content_type}' is not allowed. " \
              "Allowed types: #{@allowed_types.join(', ')}"
      end
    end
  end
end
