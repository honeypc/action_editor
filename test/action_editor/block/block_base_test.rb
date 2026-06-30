# frozen_string_literal: true

require 'test_helper'

class BlockBaseTest < Minitest::Test
  def setup
    # Ensure built-in blocks are registered in the global registry
    ActionEditor.registry.reset!
    ActionEditor.registry.register(HeadingBlock)
    ActionEditor.registry.register(ParagraphBlock)
    ActionEditor.registry.register(HeroBlock)
  end

  # ─── DSL ────────────────────────────────────────────────────────────────
  def test_block_type_derived_from_class_name
    assert_equal :heading, HeadingBlock.block_type
    assert_equal :paragraph, ParagraphBlock.block_type
    assert_equal :hero, HeroBlock.block_type
  end

  def test_field_definitions_present
    assert HeadingBlock.field_definitions.any?
    assert HeadingBlock.fields.key?(:text)
    assert HeadingBlock.fields.key?(:level)
  end

  # ─── Instantiation ────────────────────────────────────────────────────
  def test_new_with_attributes
    block = HeadingBlock.new(text: 'Hello', level: 'h2')
    assert_equal 'Hello', block.text
    assert_equal 'h2',    block.level
  end

  def test_block_has_uuid
    block = HeadingBlock.new(text: 'Hi')
    assert_match(/\A[0-9a-f-]{36}\z/, block.block_id)
  end

  # ─── Validation ────────────────────────────────────────────────────────
  def test_valid_block
    block = HeadingBlock.new(text: 'Hello', level: 'h2')
    assert_valid_block block
  end

  def test_invalid_block_missing_required
    block = HeadingBlock.new(level: 'h2')
    assert_invalid_block block
    assert block.errors[:text].any?
  end

  # ─── Serialization ─────────────────────────────────────────────────────
  def test_to_h_structure
    block = HeadingBlock.new(text: 'Title', level: 'h1')
    h = block.to_h

    assert_equal 'heading',          h['type']
    assert_equal 'Title',            h['data']['text']
    assert_equal 'h1',               h['data']['level']
    assert h.key?('id')
    assert h.key?('version')
  end

  def test_to_json_round_trip
    block = HeadingBlock.new(text: 'JSON test', level: 'h3')
    json  = block.to_json
    parsed = JSON.parse(json)
    assert_equal 'heading', parsed['type']
    assert_equal 'JSON test', parsed['data']['text']
  end

  def test_from_h_round_trip
    original    = HeadingBlock.new(text: 'From Hash', level: 'h2')
    hash        = original.to_h
    restored    = HeadingBlock.from_h(hash)

    assert_equal 'From Hash', restored.text
    assert_equal 'h2',        restored.level
  end

  # ─── Search text ────────────────────────────────────────────────────────
  def test_search_text_heading
    block = HeadingBlock.new(text: 'Find me in search')
    assert_equal 'Find me in search', block.search_text
  end

  # ─── Equality ───────────────────────────────────────────────────────────
  def test_equality
    b1 = HeadingBlock.new(text: 'Same')
    b2 = HeadingBlock.from_h(b1.to_h)
    assert_equal b1, b2
  end
end
