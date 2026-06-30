# frozen_string_literal: true

require 'test_helper'

class RegistryTest < Minitest::Test
  def setup
    @registry = ActionEditor::Registry.new
  end

  def test_register_and_find
    @registry.register(HeadingBlock)
    assert_equal HeadingBlock, @registry.find(:heading)
  end

  def test_find_returns_nil_for_unknown_type
    assert_nil @registry.find(:nonexistent)
  end

  def test_find_bang_raises_for_unknown_type
    assert_raises(ActionEditor::UnknownBlockTypeError) { @registry.find!(:unknown) }
  end

  def test_register_with_string_type
    @registry.register(ParagraphBlock)
    assert_equal ParagraphBlock, @registry.find('paragraph')
  end

  def test_all_returns_all_registered_classes
    @registry.register(HeadingBlock)
    @registry.register(ParagraphBlock)
    assert_includes @registry.all, HeadingBlock
    assert_includes @registry.all, ParagraphBlock
  end

  def test_size_returns_count
    @registry.register(HeadingBlock)
    assert_equal 1, @registry.size
  end

  def test_registered_predicate
    @registry.register(HeadingBlock)
    assert @registry.registered?(:heading)
    assert_not @registry.registered?(:nonexistent)
  end

  def test_reset_clears_all
    @registry.register(HeadingBlock)
    @registry.reset!
    assert_equal 0, @registry.size
  end

  def test_raises_for_class_without_block_type
    assert_raises(ArgumentError) { @registry.register(String) }
  end
end
