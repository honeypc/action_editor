# frozen_string_literal: true

require 'test_helper'

class BuiltinBlocksTest < Minitest::Test
  def setup
    ActionEditor.registry.reset!
    [
      HeadingBlock, ParagraphBlock, QuoteBlock, ImageBlock, GalleryBlock,
      VideoBlock, HeroBlock, FeatureBlock, PricingBlock, FaqBlock,
      ButtonBlock, DividerBlock, HtmlBlock, MarkdownBlock, EmbedBlock,
      CodeBlock, ContainerBlock
    ].each { |klass| ActionEditor.registry.register(klass) }
  end

  def test_all_builtins_are_registered
    assert_equal 17, ActionEditor.registry.size
  end

  def test_heading_block_valid
    assert_valid_block HeadingBlock.new(text: 'Hello', level: 'h1')
  end

  def test_heading_block_invalid_missing_text
    assert_invalid_block HeadingBlock.new(level: 'h2')
  end

  def test_hero_block_valid
    assert_valid_block HeroBlock.new(title: 'Welcome')
  end

  def test_button_block_valid
    assert_valid_block ButtonBlock.new(text: 'Click', url: 'https://example.com')
  end

  def test_button_block_invalid_missing_url
    assert_invalid_block ButtonBlock.new(text: 'Click')
  end

  def test_code_block_valid
    assert_valid_block CodeBlock.new(code: "puts 'hi'", language: 'ruby')
  end

  def test_image_block_valid
    assert_valid_block ImageBlock.new(image: { 'url' => 'https://img.example.com/x.jpg' })
  end

  def test_faq_block_search_text
    block = FaqBlock.new(
      heading: 'FAQ',
      items: [{ 'question' => 'Why?', 'answer' => 'Because.' }]
    )
    text = block.search_text
    assert_includes text, 'FAQ'
    assert_includes text, 'Why?'
  end

  def test_container_block_nested_collection
    ActionEditor.registry.register(HeadingBlock)
    container = ContainerBlock.new(
      columns: 2,
      blocks: [
        [{ 'type' => 'heading', 'id' => 'abc', 'version' => 1, 'data' => { 'text' => 'Col 1', 'level' => 'h2' } }],
        [{ 'type' => 'heading', 'id' => 'def', 'version' => 1, 'data' => { 'text' => 'Col 2', 'level' => 'h2' } }]
      ]
    )
    collections = container.nested_block_collections
    assert_equal 2, collections.size
    assert_equal 1, collections.first.size
  end

  def test_all_builtin_block_types_serialize
    blocks = [
      HeadingBlock.new(text: 'H', level: 'h1'),
      ParagraphBlock.new(content: ActionEditor::RichText::Content.new('P')),
      DividerBlock.new,
      CodeBlock.new(code: 'x = 1', language: 'ruby'),
      HtmlBlock.new(html: '<p>raw</p>'),
      ButtonBlock.new(text: 'Go', url: 'https://go.com'),
      EmbedBlock.new(url: 'https://youtube.com/watch?v=xyz')
    ]

    blocks.each do |block|
      h = block.to_h
      assert h.key?('type'),    "#{block.class} missing type"
      assert h.key?('data'),    "#{block.class} missing data"
      assert h.key?('id'),      "#{block.class} missing id"
      assert h.key?('version'), "#{block.class} missing version"
    end
  end
end
