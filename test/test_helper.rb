# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)
$LOAD_PATH.unshift File.expand_path('../app/blocks', __dir__)

require 'minitest/autorun'
require 'minitest/reporters'
require 'active_support'
require 'active_support/core_ext/string'
require 'active_support/core_ext/module/delegation'
require 'active_support/core_ext/hash'
require 'active_support/notifications'
require 'active_model'
require 'active_job'
require 'json'

Minitest::Reporters.use! Minitest::Reporters::DefaultReporter.new

require 'action_editor'

# Load built-in blocks
Dir[File.expand_path('../app/blocks/*.rb', __dir__)].each { |f| require f }

module ActionEditorTestHelpers
  def build_simple_document
    doc = ActionEditor::Document.new
    doc.blocks.add(HeadingBlock.new(text: 'Test Heading', level: 'h1'))
    doc.blocks.add(ParagraphBlock.new(content: ActionEditor::RichText::Content.new('Hello world')))
    doc
  end

  def assert_document(doc)
    assert_instance_of ActionEditor::Document, doc
  end

  def assert_valid_block(block)
    assert block.valid?, "Expected block to be valid, but got errors: #{block.errors.full_messages}"
  end

  def assert_invalid_block(block)
    assert_not block.valid?, 'Expected block to be invalid'
  end

  def assert_not(object, message = nil)
    message ||= "Expected #{object.inspect} to be nil or false"
    assert !object, message
  end

  def assert_not_includes(collection, obj, message = nil)
    refute_includes(collection, obj, message)
  end

  def assert_no_match(pattern, string, message = nil)
    refute_match(pattern, string, message)
  end
end

Minitest::Test.include ActionEditorTestHelpers
