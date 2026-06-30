# frozen_string_literal: true

require 'test_helper'

class RichTextTest < Minitest::Test
  # ─── Content ────────────────────────────────────────────────────────────
  def test_content_from_string
    content = ActionEditor::RichText::Content.new('Hello world')
    assert_kind_of ActionEditor::RichText::Content, content
    assert_includes content.to_plain_text, 'Hello'
  end

  def test_content_from_hash
    doc = {
      'type' => 'doc',
      'content' => [
        {
          'type' => 'paragraph',
          'content' => [{ 'type' => 'text', 'text' => 'Hello from hash' }]
        }
      ]
    }
    content = ActionEditor::RichText::Content.new(doc)
    assert_includes content.to_plain_text, 'Hello from hash'
  end

  def test_to_h_returns_hash
    content = ActionEditor::RichText::Content.new('Hi')
    assert_kind_of Hash, content.to_h
  end

  def test_blank_and_present
    empty   = ActionEditor::RichText::Content.new(nil)
    filled  = ActionEditor::RichText::Content.new('hi')
    assert   empty.blank?
    assert   filled.present?
    assert_not empty.present?
  end

  # ─── Renderer ────────────────────────────────────────────────────────────
  def test_render_paragraph_to_html
    renderer = ActionEditor::RichText::Renderer.new
    doc = {
      'type' => 'doc',
      'content' => [
        {
          'type' => 'paragraph',
          'content' => [{ 'type' => 'text', 'text' => 'Hello' }]
        }
      ]
    }
    html = renderer.to_html(doc)
    assert_includes html, '<p>'
    assert_includes html, 'Hello'
    assert_includes html, '</p>'
  end

  def test_render_heading_to_html
    renderer = ActionEditor::RichText::Renderer.new
    doc = {
      'type' => 'doc',
      'content' => [
        {
          'type' => 'heading',
          'attrs' => { 'level' => 2 },
          'content' => [{ 'type' => 'text', 'text' => 'My Heading' }]
        }
      ]
    }
    html = renderer.to_html(doc)
    assert_includes html, '<h2>'
    assert_includes html, 'My Heading'
  end

  def test_render_bold_mark
    renderer = ActionEditor::RichText::Renderer.new
    doc = {
      'type' => 'doc',
      'content' => [
        {
          'type' => 'paragraph',
          'content' => [
            {
              'type' => 'text',
              'text' => 'Bold text',
              'marks' => [{ 'type' => 'bold' }]
            }
          ]
        }
      ]
    }
    html = renderer.to_html(doc)
    assert_includes html, '<strong>Bold text</strong>'
  end

  def test_render_link_mark
    renderer = ActionEditor::RichText::Renderer.new
    doc = {
      'type' => 'doc',
      'content' => [
        {
          'type' => 'paragraph',
          'content' => [
            {
              'type' => 'text',
              'text' => 'Click me',
              'marks' => [{ 'type' => 'link', 'attrs' => { 'href' => 'https://example.com' } }]
            }
          ]
        }
      ]
    }
    html = renderer.to_html(doc)
    assert_includes html, 'href="https://example.com"'
    assert_includes html, 'Click me'
  end

  def test_render_to_plain_text
    renderer = ActionEditor::RichText::Renderer.new
    doc = {
      'type' => 'doc',
      'content' => [
        {
          'type' => 'paragraph',
          'content' => [{ 'type' => 'text', 'text' => 'Plain text' }]
        }
      ]
    }
    text = renderer.to_plain_text(doc)
    assert_includes text, 'Plain text'
    assert_not_includes text, '<p>'
  end

  def test_render_to_markdown
    renderer = ActionEditor::RichText::Renderer.new
    doc = {
      'type' => 'doc',
      'content' => [
        {
          'type' => 'heading',
          'attrs' => { 'level' => 1 },
          'content' => [{ 'type' => 'text', 'text' => 'Title' }]
        }
      ]
    }
    md = renderer.to_markdown(doc)
    assert_includes md, '# Title'
  end

  # ─── Sanitizer ───────────────────────────────────────────────────────────
  def test_sanitizer_strips_script_tags
    html      = "<p>Hello</p><script>alert('xss')</script>"
    sanitized = ActionEditor::RichText::Sanitizer.sanitize(html)
    assert_not_includes sanitized, '<script>'
    assert_includes sanitized, 'Hello'
  end

  def test_sanitizer_allows_safe_tags
    html      = '<p><strong>Bold</strong> and <em>italic</em></p>'
    sanitized = ActionEditor::RichText::Sanitizer.sanitize(html)
    assert_includes sanitized, '<strong>Bold</strong>'
    assert_includes sanitized, '<em>italic</em>'
  end

  def test_sanitizer_adds_noopener_to_external_links
    html      = '<p><a href="https://example.com">Link</a></p>'
    sanitized = ActionEditor::RichText::Sanitizer.sanitize(html)
    assert_includes sanitized, 'noopener'
  end
end
