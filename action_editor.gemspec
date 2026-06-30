# frozen_string_literal: true

require_relative 'lib/action_editor/version'

Gem::Specification.new do |spec|
  spec.name        = 'action_editor'
  spec.version     = ActionEditor::VERSION
  spec.authors     = ['ActionEditor Contributors']
  spec.email       = ['hello@actioneditor.dev']
  spec.homepage    = 'https://github.com/your-org/action_editor'
  spec.summary     = 'Rails-native content editing framework with blocks, rich text, and pluggable editor adapters.'
  spec.description = <<~DESC
    ActionEditor is a production-ready Ruby gem that provides a structured content
    editing framework for Rails applications. It offers block-based editing,
    rich text support, rendering, serialization, versioning, search indexing,
    and pluggable editor adapters (Tiptap, Editor.js, Lexical) — all following
    Rails conventions like Action Mailer and Action Text.
  DESC
  spec.license = 'MIT'

  spec.required_ruby_version = '>= 3.3.0'

  spec.metadata['homepage_uri']    = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['changelog_uri']   = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir[
    'lib/**/*',
    'app/**/*',
    'config/**/*',
    'db/**/*',
    'LICENSE',
    'README.md',
    'CHANGELOG.md'
  ]

  spec.require_paths = ['lib']

  # Core Rails dependencies
  spec.add_dependency 'actionview',    '>= 8.0'
  spec.add_dependency 'activejob',     '>= 8.0'
  spec.add_dependency 'activemodel',   '>= 8.0'
  spec.add_dependency 'activerecord',  '>= 8.0'
  spec.add_dependency 'activesupport', '>= 8.0'

  # HTML sanitization (XSS prevention)
  spec.add_dependency 'loofah', '>= 2.21'

  # Markdown rendering
  spec.add_dependency 'commonmarker', '>= 1.0'

  # Code block syntax highlighting
  spec.add_dependency 'rouge', '>= 4.0'
end
