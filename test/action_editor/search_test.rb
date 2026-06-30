# frozen_string_literal: true

require 'test_helper'

class SearchTest < Minitest::Test
  def setup
    ActionEditor.registry.reset!
    ActionEditor.registry.register(HeadingBlock)
    ActionEditor.registry.register(ParagraphBlock)
    ActionEditor.registry.register(FaqBlock)
    ActionEditor.registry.register(FeatureBlock)
  end

  def test_extractor_returns_string
    doc = build_simple_document
    extractor = ActionEditor::Search::Extractor.new
    text = extractor.extract(doc)
    assert_kind_of String, text
    assert_includes text, 'Test Heading'
    assert_includes text, 'Hello world'
  end

  def test_extract_normalized
    doc = build_simple_document
    extractor = ActionEditor::Search::Extractor.new
    text = extractor.extract_normalized(doc)
    assert_kind_of String, text
    assert_no_match(/\s{2,}/, text) # no double spaces
  end

  def test_extract_by_block
    doc = build_simple_document
    extractor = ActionEditor::Search::Extractor.new
    by_block = extractor.extract_by_block(doc)
    assert_kind_of Array, by_block
    assert_equal 2, by_block.size
    assert by_block.first.key?(:id)
    assert by_block.first.key?(:type)
    assert by_block.first.key?(:text)
  end

  def test_faq_block_search_text_includes_answers
    faq = FaqBlock.new(
      items: [
        { 'question' => 'What is it?', 'answer' => 'It is great.' }
      ]
    )
    assert_includes faq.search_text, 'What is it?'
    assert_includes faq.search_text, 'It is great.'
  end

  def test_search_text_empty_for_divider
    ActionEditor.registry.register(DividerBlock)
    divider = DividerBlock.new
    assert_equal '', divider.search_text
  end
end
