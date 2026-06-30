╔═══════════════════════════════════════════════════════════╗
║           ActionEditor successfully installed!            ║
╚═══════════════════════════════════════════════════════════╝

Next steps:

1. Run the migration:
   $ rails db:migrate

2. Add has_action_editor to your model:
   class Page < ApplicationRecord
     has_action_editor :content
   end

3. Add a JSONB column to your model (if not exists):
   $ rails generate action_editor:migration Page content

4. Configure ActionEditor in config/initializers/action_editor.rb

5. In your controller:
   include ActionEditor::ControllerHelpers

   def page_params
     params.require(:page).permit(:title, action_editor_params(:content))
   end

6. In your view:
   <%= render_action_editor(@page.content) %>

Documentation: https://github.com/your-org/action_editor/tree/main/docs
