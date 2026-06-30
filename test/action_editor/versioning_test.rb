# frozen_string_literal: true

require 'test_helper'

class VersioningTest < Minitest::Test
  def setup
    ActionEditor.registry.reset!
    ActionEditor.registry.register(HeadingBlock)
    ActionEditor.registry.register(ParagraphBlock)
  end

  # ─── Version ────────────────────────────────────────────────────────────
  def test_version_to_s
    v = ActionEditor::Versioning::Version.new(2)
    assert_equal 'v2', v.to_s
  end

  def test_version_comparable
    v1 = ActionEditor::Versioning::Version.new(1)
    v2 = ActionEditor::Versioning::Version.new(2)
    assert v1 < v2
    assert v2 > v1
  end

  # ─── Migration ────────────────────────────────────────────────────────────
  def test_migration_raises_for_unimplemented_up
    mig = ActionEditor::Versioning::Migration.new
    assert_raises(NotImplementedError) { mig.up({}) }
  end

  # ─── Migrator ────────────────────────────────────────────────────────────
  def test_migrator_applies_upgrade
    migrator = ActionEditor::Versioning::Migrator.new

    migration = Class.new(ActionEditor::Versioning::Migration) do
      def self.from_version = 1
      def self.to_version   = 2

      def up(doc)
        doc['blocks'].each { |b| b['data']['migrated'] = true }
        doc
      end
    end

    migrator.register(migration)

    doc = ActionEditor::Document.from_h({
                                          'version' => 1,
                                          'blocks' => [{ 'type' => 'heading',
                                                         'data' => { 'text' => 'Hi', 'level' => 'h2' } }]
                                        })

    migrated = migrator.migrate(doc, from: 1, to: 2)
    assert_equal 2, migrated.version
  end

  def test_migrator_raises_without_registered_path
    migrator = ActionEditor::Versioning::Migrator.new
    doc = ActionEditor::Document.empty

    assert_raises(ActionEditor::MigrationError) { migrator.migrate(doc, from: 1, to: 2) }
  end

  def test_migrator_no_op_same_version
    migrator = ActionEditor::Versioning::Migrator.new
    doc      = build_simple_document
    result   = migrator.migrate(doc, from: 1, to: 1)
    assert_equal doc, result
  end
end
