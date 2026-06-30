/**
 * Tiptap adapter for ActionEditor Stimulus controller.
 *
 * This adapter:
 * 1. Mounts a Tiptap editor instance in the provided container.
 * 2. Translates ActionEditor document format ↔ Tiptap ProseMirror JSON.
 * 3. Reports changes back to the Stimulus controller.
 *
 * The application must install Tiptap separately:
 *   yarn add @tiptap/core @tiptap/starter-kit
 */

export class TiptapAdapter {
  /**
   * @param {ActionEditorController} controller
   */
  constructor(controller) {
    this._controller = controller
    this._editor     = null
  }

  /**
   * Mount Tiptap in the container with the given ActionEditor document.
   *
   * @param {HTMLElement} container
   * @param {Object} document — ActionEditor canonical document
   */
  async initialize(container, document) {
    const { Editor, extensions } = await this._loadTiptap()
    if (!Editor) return

    const prosemirrorDoc = this._fromActionEditorDocument(document)

    this._editor = new Editor({
      element:    container,
      extensions: extensions,
      content:    prosemirrorDoc,
      onUpdate:   ({ editor }) => {
        const json = editor.getJSON()
        this._controller.onEditorChange(json)
      },
    })
  }

  /**
   * Update editor content.
   * @param {Object} document
   */
  setContent(document) {
    const prosemirrorDoc = this._fromActionEditorDocument(document)
    this._editor?.commands.setContent(prosemirrorDoc)
  }

  /**
   * Destroy the Tiptap instance.
   */
  destroy() {
    this._editor?.destroy()
    this._editor = null
  }

  // ─── Private ──────────────────────────────────────────────────────────────

  /**
   * Convert ActionEditor document to ProseMirror doc JSON.
   * @param {Object} doc
   * @returns {Object}
   */
  _fromActionEditorDocument(doc) {
    const nodes = (doc.blocks || []).map(block => this._mapBlock(block)).filter(Boolean)
    return { type: "doc", content: nodes }
  }

  _mapBlock(block) {
    const { type, data } = block
    switch (type) {
      case "heading":
        return {
          type: "heading",
          attrs: { level: parseInt(data.level?.replace("h", "")) || 2 },
          content: [{ type: "text", text: data.text || "" }]
        }
      case "paragraph":
        return {
          type: "paragraph",
          content: [{ type: "text", text: typeof data.content === "string" ? data.content : "" }]
        }
      case "code":
        return {
          type: "codeBlock",
          attrs: { language: data.language || "" },
          content: [{ type: "text", text: data.code || "" }]
        }
      case "quote":
        return {
          type: "blockquote",
          content: [{ type: "paragraph", content: [{ type: "text", text: typeof data.content === "string" ? data.content : "" }] }]
        }
      case "divider":
        return { type: "horizontalRule" }
      case "image":
        return { type: "image", attrs: { src: data.image?.url, alt: data.alt || "", title: data.caption || "" } }
      default:
        return null
    }
  }

  async _loadTiptap() {
    try {
      const [coreModule, starterModule] = await Promise.all([
        import("@tiptap/core"),
        import("@tiptap/starter-kit"),
      ])
      return { Editor: coreModule.Editor, extensions: [starterModule.default] }
    } catch (e) {
      console.error("[ActionEditor] Could not load Tiptap. Make sure @tiptap/core is installed:", e)
      return {}
    }
  }
}
