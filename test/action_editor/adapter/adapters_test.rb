# frozen_string_literal: true

require 'test_helper'

class AdaptersTest < Minitest::Test
  def setup
    ActionEditor.registry.reset!
    ActionEditor.registry.register(HeadingBlock)
    ActionEditor.registry.register(ParagraphBlock)
    ActionEditor.registry.register(CodeBlock)
    ActionEditor.registry.register(QuoteBlock)
    ActionEditor.registry.register(DividerBlock)
    ActionEditor.registry.register(HtmlBlock)
    ActionEditor.registry.register(ImageBlock)
    ActionEditor.registry.register(EmbedBlock)
  end

  # ─── Editor.js ────────────────────────────────────────────────────────────
  def test_editor_js_parse
    payload = {
      'time' => 1_000_000,
      'blocks' => [
        { 'type' => 'header',    'data' => { 'text' => 'Hello', 'level' => 1 } },
        { 'type' => 'paragraph', 'data' => { 'text' => 'World' } },
        { 'type' => 'code',      'data' => { 'code' => "puts 'hi'" } }
      ],
      'version' => '2.28.2'
    }

    adapter = ActionEditor::Adapter::EditorJs.new
    doc     = adapter.parse(payload)

    assert_document doc
    assert_equal 3, doc.blocks.size
    assert_equal :heading,   doc.blocks.first.class.block_type
    assert_equal 'Hello',    doc.blocks.first.text
    assert_equal 'h1',       doc.blocks.first.level
    assert_equal :paragraph, doc.blocks.to_a[1].class.block_type
    assert_equal :code,      doc.blocks.to_a[2].class.block_type
  end

  def test_editor_js_serialize_round_trip
    adapter  = ActionEditor::Adapter::EditorJs.new
    original = {
      'time' => 1_000,
      'blocks' => [
        { 'type' => 'header',    'data' => { 'text' => 'Round Trip', 'level' => 2 } },
        { 'type' => 'paragraph', 'data' => { 'text' => 'Content' } }
      ],
      'version' => '2.28.2'
    }

    doc         = adapter.parse(original)
    serialized  = adapter.serialize(doc)

    assert_equal 'header', serialized['blocks'].first['type']
    assert_equal 'Round Trip', serialized['blocks'].first['data']['text']
  end

  def test_editor_js_delimiter_becomes_divider
    payload = {
      'blocks' => [{ 'type' => 'delimiter', 'data' => {} }]
    }
    adapter = ActionEditor::Adapter::EditorJs.new
    doc     = adapter.parse(payload)
    assert_equal :divider, doc.blocks.first.class.block_type
  end

  # ─── Tiptap ───────────────────────────────────────────────────────────────
  def test_tiptap_parse
    payload = {
      'type' => 'doc',
      'content' => [
        {
          'type' => 'heading',
          'attrs' => { 'level' => 2 },
          'content' => [{ 'type' => 'text', 'text' => 'Tiptap Heading' }]
        },
        {
          'type' => 'paragraph',
          'content' => [{ 'type' => 'text', 'text' => 'Tiptap paragraph' }]
        }
      ]
    }

    adapter = ActionEditor::Adapter::Tiptap.new
    doc     = adapter.parse(payload)

    assert_document doc
    assert_equal 2,        doc.blocks.size
    assert_equal :heading, doc.blocks.first.class.block_type
    assert_equal 'Tiptap Heading', doc.blocks.first.text
    assert_equal 'h2',             doc.blocks.first.level
  end

  def test_tiptap_horizontal_rule_becomes_divider
    payload = {
      'type' => 'doc',
      'content' => [{ 'type' => 'horizontalRule' }]
    }
    adapter = ActionEditor::Adapter::Tiptap.new
    doc     = adapter.parse(payload)
    assert_equal :divider, doc.blocks.first.class.block_type
  end

  def test_tiptap_serialize_round_trip
    adapter = ActionEditor::Adapter::Tiptap.new

    payload = {
      'type' => 'doc',
      'content' => [
        {
          'type' => 'heading',
          'attrs' => { 'level' => 1 },
          'content' => [{ 'type' => 'text', 'text' => 'Back Again' }]
        }
      ]
    }

    doc        = adapter.parse(payload)
    serialized = adapter.serialize(doc)

    assert_equal 'doc', serialized['type']
    heading_node = serialized['content'].find { |n| n['type'] == 'heading' }
    assert heading_node
    assert_equal 1, heading_node['attrs']['level']
  end

  # ─── Lexical ─────────────────────────────────────────────────────────────
  def test_lexical_parse
    payload = {
      'root' => {
        'type' => 'root',
        'direction' => 'ltr',
        'children' => [
          {
            'type' => 'heading',
            'tag' => 'h2',
            'children' => [{ 'type' => 'text', 'text' => 'Lexical Heading', 'version' => 1 }]
          },
          {
            'type' => 'paragraph',
            'children' => [{ 'type' => 'text', 'text' => 'Lexical para', 'version' => 1 }],
            'direction' => 'ltr'
          }
        ]
      }
    }

    adapter = ActionEditor::Adapter::Lexical.new
    doc     = adapter.parse(payload)

    assert_document doc
    assert_equal 2,        doc.blocks.size
    assert_equal :heading, doc.blocks.first.class.block_type
    assert_equal 'Lexical Heading', doc.blocks.first.text
  end

  def test_lexical_serialize_round_trip
    adapter = ActionEditor::Adapter::Lexical.new

    payload = {
      'root' => {
        'type' => 'root',
        'children' => [
          {
            'type' => 'heading',
            'tag' => 'h3',
            'children' => [{ 'type' => 'text', 'text' => 'Test', 'version' => 1 }]
          }
        ]
      }
    }

    doc        = adapter.parse(payload)
    serialized = adapter.serialize(doc)

    assert_equal 'root', serialized['root']['type']
    heading = serialized['root']['children'].find { |n| n['type'] == 'heading' }
    assert heading
    assert_equal 'h3', heading['tag']
  end
end
