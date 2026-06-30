/**
 * ActionEditor JavaScript entry point.
 *
 * This module exports the Stimulus controller factory and adapter utilities.
 * Import this in your application.js to register the ActionEditor controller.
 *
 * @example
 *   // app/javascript/application.js
 *   import { Application } from "@hotwired/stimulus"
 *   import { registerActionEditor } from "action_editor"
 *
 *   const application = Application.start()
 *   registerActionEditor(application)
 */

export { default as ActionEditorController } from "./controllers/action_editor_controller"
export { registerActionEditor } from "./register"
export { EditorJsAdapter } from "./adapters/editor_js_adapter"
export { TiptapAdapter } from "./adapters/tiptap_adapter"
