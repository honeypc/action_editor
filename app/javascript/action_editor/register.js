/**
 * Register the ActionEditor Stimulus controller with a Stimulus Application.
 *
 * @param {import("@hotwired/stimulus").Application} application
 */
import ActionEditorController from "./controllers/action_editor_controller"

export function registerActionEditor(application) {
  application.register("action-editor", ActionEditorController)
}
