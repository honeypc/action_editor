# frozen_string_literal: true

require 'active_support'
require 'active_support/core_ext/string'
require 'active_support/core_ext/module/delegation'
require 'active_support/core_ext/hash'
require 'active_support/notifications'
require 'active_model'

require_relative 'action_editor/version'
require_relative 'action_editor/errors'
require_relative 'action_editor/configuration'
require_relative 'action_editor/registry'

# Field system
require_relative 'action_editor/field/base'
require_relative 'action_editor/field/registry'
require_relative 'action_editor/field/types/string_field'
require_relative 'action_editor/field/types/text_field'
require_relative 'action_editor/field/types/rich_text_field'
require_relative 'action_editor/field/types/integer_field'
require_relative 'action_editor/field/types/float_field'
require_relative 'action_editor/field/types/decimal_field'
require_relative 'action_editor/field/types/boolean_field'
require_relative 'action_editor/field/types/color_field'
require_relative 'action_editor/field/types/date_field'
require_relative 'action_editor/field/types/datetime_field'
require_relative 'action_editor/field/types/url_field'
require_relative 'action_editor/field/types/email_field'
require_relative 'action_editor/field/types/phone_field'
require_relative 'action_editor/field/types/image_field'
require_relative 'action_editor/field/types/attachment_field'
require_relative 'action_editor/field/types/gallery_field'
require_relative 'action_editor/field/types/repeater_field'
require_relative 'action_editor/field/types/object_field'
require_relative 'action_editor/field/types/array_field'
require_relative 'action_editor/field/types/enum_field'
require_relative 'action_editor/field/types/relation_field'
require_relative 'action_editor/field/types/json_field'

# Rich text
require_relative 'action_editor/rich_text/content'
require_relative 'action_editor/rich_text/renderer'
require_relative 'action_editor/rich_text/sanitizer'

# Block system
require_relative 'action_editor/block/search'
require_relative 'action_editor/block/serialization'
require_relative 'action_editor/block/rendering'
require_relative 'action_editor/block/class_methods'
require_relative 'action_editor/block/base'

# Document
require_relative 'action_editor/document/schema'
require_relative 'action_editor/document/block_collection'
require_relative 'action_editor/document'

# Serializers
require_relative 'action_editor/serializer/base'
require_relative 'action_editor/serializer/json_serializer'
require_relative 'action_editor/serializer/html_serializer'
require_relative 'action_editor/serializer/markdown_serializer'
require_relative 'action_editor/serializer/text_serializer'

# Renderers
require_relative 'action_editor/renderer/base'
require_relative 'action_editor/renderer/html_renderer'
require_relative 'action_editor/renderer/json_renderer'
require_relative 'action_editor/renderer/markdown_renderer'
require_relative 'action_editor/renderer/text_renderer'

# Adapters
require_relative 'action_editor/adapter/base'
require_relative 'action_editor/adapter/editor_js'
require_relative 'action_editor/adapter/tiptap'
require_relative 'action_editor/adapter/lexical'

# Versioning
require_relative 'action_editor/versioning/version'
require_relative 'action_editor/versioning/migration'
require_relative 'action_editor/versioning/migrator'

# Search
require_relative 'action_editor/search/extractor'
require_relative 'action_editor/search/index_job'

# Attachments
require_relative 'action_editor/attachments/upload_validator'

# ActiveRecord integration
require_relative 'action_editor/attribute_serializer'
require_relative 'action_editor/validatable'
require_relative 'action_editor/model'

# Controller helpers
require_relative 'action_editor/controller_helpers'

# Notifications
require_relative 'action_editor/notifications'

# Engine (loaded last so everything is defined)
require_relative 'action_editor/engine' if defined?(Rails)

# ActionEditor is a Rails-native content editing framework providing block-based
# editing, rich text, rendering, serialization, versioning, and pluggable
# editor adapters.
#
# @example Basic usage
#   class Page < ApplicationRecord
#     has_action_editor :content
#   end
#
#   page = Page.new
#   page.content.blocks << HeroBlock.new(title: "Welcome")
#   page.content.render
module ActionEditor
  class << self
    # Access or build the global configuration.
    #
    # @return [ActionEditor::Configuration]
    def configuration
      @configuration ||= Configuration.new
    end

    # Configure ActionEditor.
    #
    # @yieldparam config [ActionEditor::Configuration]
    # @return [ActionEditor::Configuration]
    def configure
      yield configuration
      configuration
    end

    # Access the global block registry.
    #
    # @return [ActionEditor::Registry]
    def registry
      @registry ||= Registry.new
    end

    # Register a block class in the global registry.
    #
    # @param block_class [Class]
    # @return [Class]
    delegate :register, to: :registry

    # Reset all configuration and registrations. For use in tests only.
    def reset!
      @configuration = nil
      registry.reset!
    end
  end
end
