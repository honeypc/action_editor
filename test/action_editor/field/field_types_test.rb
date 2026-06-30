# frozen_string_literal: true

require 'test_helper'

class FieldTypesTest < Minitest::Test
  # ─── StringField ─────────────────────────────────────────────────────────
  def test_string_cast
    field = ActionEditor::Field::Types::StringField.new(:title)
    assert_equal 'hello', field.cast('hello')
    assert_equal '42',    field.cast(42)
  end

  def test_string_max_length_validation
    field = ActionEditor::Field::Types::StringField.new(:title, max_length: 5)
    errors = {}
    field.validate('toolong', errors)
    assert(errors[:title].any? { |e| e.include?('too long') })
  end

  def test_string_required_validation
    field = ActionEditor::Field::Types::StringField.new(:title, required: true)
    errors = {}
    field.validate(nil, errors)
    assert(errors[:title].any? { |e| e.include?('blank') })
  end

  # ─── IntegerField ─────────────────────────────────────────────────────────
  def test_integer_cast
    field = ActionEditor::Field::Types::IntegerField.new(:count)
    assert_equal 42, field.cast('42')
    assert_equal 0,  field.cast(0)
  end

  def test_integer_cast_raises_for_invalid
    field = ActionEditor::Field::Types::IntegerField.new(:count)
    assert_raises(ActionEditor::FieldCastError) { field.cast('abc') }
  end

  def test_integer_range_validation
    field = ActionEditor::Field::Types::IntegerField.new(:count, min: 1, max: 10)
    errors = {}
    field.validate(0, errors)
    assert(errors[:count].any? { |e| e.include?('at least') })
    errors.clear
    field.validate(11, errors)
    assert(errors[:count].any? { |e| e.include?('at most') })
  end

  # ─── BooleanField ─────────────────────────────────────────────────────────
  def test_boolean_cast_truthy
    field = ActionEditor::Field::Types::BooleanField.new(:active)
    assert_equal true,  field.cast(true)
    assert_equal true,  field.cast('1')
    assert_equal true,  field.cast('true')
    assert_equal false, field.cast('false')
    assert_equal false, field.cast(0)
  end

  # ─── ColorField ─────────────────────────────────────────────────────────
  def test_color_validation
    field = ActionEditor::Field::Types::ColorField.new(:color)
    errors = {}
    field.validate('not-a-color', errors)
    assert errors[:color].any?
    errors.clear
    field.validate('#fff', errors)
    assert_nil errors[:color]
    field.validate('#ffffff', errors)
    assert_nil errors[:color]
  end

  # ─── EmailField ─────────────────────────────────────────────────────────
  def test_email_validation
    field = ActionEditor::Field::Types::EmailField.new(:email)
    errors = {}
    field.validate('notanemail', errors)
    assert errors[:email].any?
    errors.clear
    field.validate('user@example.com', errors)
    assert_nil errors[:email]
  end

  # ─── EnumField ─────────────────────────────────────────────────────────
  def test_enum_validation
    field = ActionEditor::Field::Types::EnumField.new(:level, values: %w[h1 h2 h3])
    errors = {}
    field.validate('h4', errors)
    assert(errors[:level].any? { |e| e.include?('must be one of') })
    errors.clear
    field.validate('h2', errors)
    assert_nil errors[:level]
  end

  # ─── Default values ─────────────────────────────────────────────────────
  def test_default_value_returned_for_nil
    field = ActionEditor::Field::Types::StringField.new(:title, default: 'Untitled')
    assert_equal 'Untitled', field.cast(nil)
  end
end
