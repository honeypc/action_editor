# frozen_string_literal: true

require 'test_helper'

class SerializersTest < Minitest::Test
  def setup
    ActionEditor.registry.reset!
    ActionEditor.registry.register(HeadingBlock)
    ActionEditor.registry.register(ParagraphBlock)
    ActionEditor.registry.register(DividerBlock)
    ActionEditor.registry.register(CodeBlock)
    ActionEditor.registry.register(HtmlBlock)
    ActionEditor.registry.register(MarkdownBlock)
    ActionEditor.registry.register(ImageBlock)
    ActionEditor.registry.register(ButtonBlock)
    ActionEditor.registry.register(QuoteBlock)
  end

  def build_test_doc
    doc = ActionEditor::Document.new
    doc.blocks.add(HeadingBlock.new(text: 'Title', level: 'h1'))
    doc.blocks.add(ParagraphBlock.new(content: ActionEditor::RichText::Content.new('Body text')))
    doc.blocks.add(DividerBlock.new)
    doc
  end

  # ─── JSON ────────────────────────────────────────────────────────────────
  def test_json_serialize_produces_valid_json
    doc  = build_test_doc
    json = ActionEditor::Serializer::JsonSerializer.new.serialize(doc)
    parsed = JSON.parse(json)
    assert parsed.key?('version')
    assert_equal 3, parsed['blocks'].size
  end

  # ─── HTML ────────────────────────────────────────────────────────────────
  def test_html_serialize_contains_heading
    doc  = build_test_doc
    html = ActionEditor::Serializer::HtmlSerializer.new.serialize(doc)
    assert_includes html, 'Title'
    assert_includes html, '<h1>'
  end

  def test_html_serialize_contains_paragraph
    doc  = build_test_doc
    html = ActionEditor::Serializer::HtmlSerializer.new.serialize(doc)
    assert_includes html, '<p>'
  end

  def test_html_serializer_escapes_user_content
    doc = ActionEditor::Document.new
    doc.blocks.add(HeadingBlock.new(text: '<script>alert("xss")</script>', level: 'h2'))
    html = ActionEditor::Serializer::HtmlSerializer.new.serialize(doc)
    assert_not_includes html, '<script>'
    assert_includes html, '&lt;script&gt;'
  end

  def test_html_serializer_sanitizes_html_block
    doc = ActionEditor::Document.new
    doc.blocks.add(HtmlBlock.new(html: '<p>Safe</p><script>bad()</script>'))
    html = ActionEditor::Serializer::HtmlSerializer.new.serialize(doc)
    assert_includes html, 'Safe'
    assert_not_includes html, 'bad()'
  end

  # ─── Markdown ────────────────────────────────────────────────────────────
  def test_markdown_serialize_contains_heading
    doc = build_test_doc
    md  = ActionEditor::Serializer::MarkdownSerializer.new.serialize(doc)
    assert_includes md, '# Title'
  end

  def test_markdown_serialize_divider
    doc = ActionEditor::Document.new
    doc.blocks.add(DividerBlock.new)
    md = ActionEditor::Serializer::MarkdownSerializer.new.serialize(doc)
    assert_includes md, '---'
  end

  # ─── Text ────────────────────────────────────────────────────────────────
  def test_text_serialize_returns_plain_text
    doc  = build_test_doc
    text = ActionEditor::Serializer::TextSerializer.new.serialize(doc)
    assert_includes text, 'Title'
    assert_not_includes text, '<h1>'
  end
end
