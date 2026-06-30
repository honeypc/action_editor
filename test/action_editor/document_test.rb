# frozen_string_literal: true

require 'test_helper'

class DocumentTest < Minitest::Test
  def setup
    ActionEditor.registry.reset!
    ActionEditor.registry.register(HeadingBlock)
    ActionEditor.registry.register(ParagraphBlock)
    ActionEditor.registry.register(HeroBlock)
    ActionEditor.registry.register(DividerBlock)
  end

  # ─── Creation ────────────────────────────────────────────────────────────
  def test_document_empty
    doc = ActionEditor::Document.empty
    assert_document doc
    assert doc.blocks.empty?
  end

  def test_document_has_version
    doc = ActionEditor::Document.new
    assert_equal ActionEditor::Document::SCHEMA_VERSION, doc.version
  end

  # ─── Block collection ────────────────────────────────────────────────────
  def test_adding_blocks
    doc = ActionEditor::Document.new
    doc.blocks.add(HeadingBlock.new(text: 'Hello'))
    assert_equal 1, doc.blocks.size
  end

  def test_removing_blocks
    doc   = build_simple_document
    block = doc.blocks.first
    doc.blocks.remove(block)
    assert_equal 1, doc.blocks.size
    assert_not_includes doc.blocks, block
  end

  # ─── Serialization ───────────────────────────────────────────────────────
  def test_to_h_structure
    doc = build_simple_document
    h   = doc.to_h

    assert h.key?('version')
    assert h.key?('blocks')
    assert h.key?('metadata')
    assert_equal 2, h['blocks'].size
  end

  def test_from_h_round_trip
    original   = build_simple_document
    hash       = original.to_h
    restored   = ActionEditor::Document.from_h(hash)

    assert_equal 2, restored.blocks.size
    assert_equal :heading,   restored.blocks.first.class.block_type
    assert_equal :paragraph, restored.blocks.to_a.last.class.block_type
  end

  def test_from_json_round_trip
    original = build_simple_document
    json     = original.to_json
    restored = ActionEditor::Document.from_json(json)

    assert_equal 2, restored.blocks.size
  end

  def test_unknown_block_type_is_skipped
    hash = {
      'version' => 1,
      'blocks' => [
        { 'type' => 'nonexistent_xyz', 'data' => {} },
        { 'type' => 'heading', 'data' => { 'text' => 'Kept' } }
      ]
    }
    doc = ActionEditor::Document.from_h(hash)
    assert_equal 1, doc.blocks.size
    assert_equal :heading, doc.blocks.first.class.block_type
  end

  # ─── Search text ─────────────────────────────────────────────────────────
  def test_search_text_concatenates_all_blocks
    doc   = build_simple_document
    text  = doc.search_text
    assert_includes text, 'Test Heading'
    assert_includes text, 'Hello world'
  end

  # ─── Output formats ──────────────────────────────────────────────────────
  def test_to_html_returns_string
    doc  = build_simple_document
    html = doc.to_html
    assert_kind_of String, html
    assert_includes html, 'Test Heading'
  end

  def test_to_markdown_returns_string
    doc = build_simple_document
    md  = doc.to_markdown
    assert_kind_of String, md
    assert_includes md, 'Test Heading'
  end

  def test_to_text_returns_string
    doc  = build_simple_document
    text = doc.to_text
    assert_kind_of String, text
  end

  # ─── Validity ────────────────────────────────────────────────────────────
  def test_valid_document
    doc = build_simple_document
    assert doc.valid?
  end

  def test_invalid_block_reported
    doc = ActionEditor::Document.new
    doc.blocks.add(HeadingBlock.new) # missing required text
    assert_not doc.valid?
    assert doc.errors_by_block.any?
  end
end
