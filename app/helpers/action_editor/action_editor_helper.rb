# frozen_string_literal: true

module ActionEditor
  # View helpers for rendering ActionEditor content in Rails views.
  # Automatically included in ActionView::Base via the engine.
  #
  # @example
  #   <%= render_action_editor(page.content) %>
  #   <%= render_block(@block) %>
  module ActionEditorHelper
    # Render a full ActionEditor document using the partial renderer.
    #
    # @param document [ActionEditor::Document]
    # @param layout   [String, nil] optional layout wrapper
    # @param options  [Hash]        passed to the partial
    # @return [String] HTML-safe rendered output
    def render_action_editor(document, layout: nil, **_options)
      return ''.html_safe if document.nil?

      renderer = ActionEditor::Renderer::PartialRenderer.new(self)
      renderer.render_document(document, layout: layout).html_safe
    end

    # Render a single ActionEditor block.
    #
    # @param block   [ActionEditor::Block::Base]
    # @param locals  [Hash]
    # @return [String] HTML-safe rendered output
    def render_block(block, **locals)
      return ''.html_safe if block.nil?

      renderer = ActionEditor::Renderer::PartialRenderer.new(self)
      renderer.render_block(block, locals: locals).html_safe
    end

    # Render a hidden form field that holds the serialized document JSON.
    # Used to wire the editor's output back to a Rails form.
    #
    # @param form       [ActionView::Helpers::FormBuilder]
    # @param field_name [Symbol]  the document field
    # @param adapter    [Symbol]  the editor adapter to configure
    # @param options    [Hash]    HTML options
    # @return [String] HTML-safe field tag
    def action_editor_tag(form, field_name, adapter: nil, **)
      adapter_name = adapter || ActionEditor.configuration.default_adapter
      document     = form.object.public_send(field_name)
      value        = document.is_a?(ActionEditor::Document) ? document.to_json : '{}'

      data_attrs = {
        controller: 'action-editor',
        'action-editor-adapter': adapter_name.to_s,
        'action-editor-document': value
      }

      form.hidden_field(
        field_name,
        value: value,
        data: data_attrs,
        **
      )
    end
  end
end
