/**
 * Editor.js adapter for ActionEditor Stimulus controller.
 *
 * This adapter:
 * 1. Mounts an Editor.js instance in the provided container.
 * 2. Translates the Editor.js initial data from ActionEditor's document format.
 * 3. On change, serializes the Editor.js output and passes it back to the controller.
 *
 * The application must import Editor.js separately:
 *   import EditorJS from "@editorjs/editorjs"
 *
 * @example
 *   // action_editor.js
 *   import { registerActionEditor } from "action_editor"
 *   import { Application } from "@hotwired/stimulus"
 *   const application = Application.start()
 *   registerActionEditor(application)
 */

export class EditorJsAdapter {
  /**
   * @param {ActionEditorController} controller — the parent Stimulus controller
   */
  constructor(controller) {
    this._controller = controller
    this._editor     = null
  }

  /**
   * Mount Editor.js in the given container with the given ActionEditor document.
   *
   * @param {HTMLElement} container
   * @param {Object} document — ActionEditor canonical document
   */
  async initialize(container, document) {
    const EditorJS = await this._loadEditorJS()
    if (!EditorJS) return

    const editorJsData = this._fromActionEditorDocument(document)

    this._editor = new EditorJS({
      holder:   container,
      data:     editorJsData,
      onChange: async () => {
        const output = await this._editor.save()
        this._controller.onEditorChange(output)
      },
      // Tools are configured by the host application
      tools: window.ActionEditorTools || {},
    })
  }

  /**
   * Update editor content programmatically.
   * @param {Object} document — ActionEditor canonical document
   */
  setContent(document) {
    const editorJsData = this._fromActionEditorDocument(document)
    this._editor?.render(editorJsData)
  }

  /**
   * Destroy the editor instance.
   */
  destroy() {
    this._editor?.destroy()
    this._editor = null
  }

  // ─── Private ──────────────────────────────────────────────────────────────

  /**
   * Convert ActionEditor document to Editor.js data format.
   * @param {Object} doc
   * @returns {Object}
   */
  _fromActionEditorDocument(doc) {
    const blocks = (doc.blocks || []).map(block => this._mapBlock(block))
    return { blocks: blocks.filter(Boolean) }
  }

  _mapBlock(block) {
    const { type, data } = block
    switch (type) {
      case "heading":
        return { type: "header", data: { text: data.text, level: parseInt(data.level?.replace("h", "")) || 2 } }
      case "paragraph":
        return { type: "paragraph", data: { text: data.content || "" } }
      case "image":
        return { type: "image", data: { file: { url: data.image?.url }, caption: data.caption || "" } }
      case "quote":
        return { type: "quote", data: { text: data.content || "", caption: data.citation || "" } }
      case "code":
        return { type: "code", data: { code: data.code || "" } }
      case "divider":
        return { type: "delimiter", data: {} }
      case "html":
        return { type: "raw", data: { html: data.html || "" } }
      default:
        return { type, data }
    }
  }

  async _loadEditorJS() {
    if (window.EditorJS) return window.EditorJS
    try {
      const module = await import("@editorjs/editorjs")
      return module.default
    } catch (e) {
      console.error("[ActionEditor] Could not load EditorJS. Make sure @editorjs/editorjs is installed:", e)
      return null
    }
  }
}
