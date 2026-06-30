# Changelog

All notable changes to ActionEditor will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
ActionEditor follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

### Added
- Initial release of ActionEditor gem
- `has_action_editor` ActiveRecord macro
- 17 built-in block types (Heading, Paragraph, Hero, Image, Gallery, Video, Quote, Feature, Pricing, FAQ, Button, Divider, HTML, Markdown, Embed, Code, Container)
- 20 typed field types with validation
- Editor adapters: Editor.js, Tiptap (ProseMirror), Lexical
- HTML, Markdown, JSON, and plain text serializers
- Rails partial renderer and standalone HTML renderer
- `RichText::Content` — ActionText-independent rich text
- Loofah-based HTML sanitizer (XSS prevention)
- Full versioning with migration API
- Search text extraction (`search_text`, `Extractor`)
- Active Storage attachment validation
- Stimulus controller with Editor.js and Tiptap JS adapters
- Generators: `install`, `block`, `migration`
- Rails Engine with autoloading and initializers
- ActiveSupport Notifications instrumentation
- Comprehensive Minitest test suite
- Full documentation in README

---

## [0.1.0] — TBD

Initial release.
