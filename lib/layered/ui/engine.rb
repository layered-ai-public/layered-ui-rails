module Layered
  module Ui
    class Engine < ::Rails::Engine
      isolate_namespace Layered::Ui

      initializer "layered-ui-rails.importmap", before: "importmap" do |app|
        # Importmap is optional in host apps; only configure pins when available.
        next unless app.config.respond_to?(:importmap)

        app.config.importmap.paths << Engine.root.join("config/importmap.rb")
      end

      initializer "layered-ui-rails.assets" do |app|
        app.config.assets.paths << Engine.root.join("app/assets/fonts")
        app.config.assets.paths << Engine.root.join("app/assets/images")
        app.config.assets.paths << Engine.root.join("app/javascript")
      end

      initializer "layered-ui-rails.pagy" do
        if defined?(Pagy)
          ActiveSupport.on_load(:action_controller) do
            include Pagy::Method
          end
        end
      end

      initializer "layered-ui-rails.helpers" do
        ActiveSupport.on_load(:action_controller) do
          helper Layered::Ui::AuthenticationHelper
          helper Layered::Ui::BodyHelper
          helper Layered::Ui::BreadcrumbsHelper
          helper Layered::Ui::ComboboxHelper
          helper Layered::Ui::NavigationHelper
          helper Layered::Ui::PagyHelper
          helper Layered::Ui::TableHelper
          helper Layered::Ui::TitleBarHelper
          helper Layered::Ui::FormHelper
          helper Layered::Ui::HeaderHelper
          helper Layered::Ui::IconHelper
          helper Layered::Ui::ModalHelper
          helper Layered::Ui::PopoverHelper
          helper Layered::Ui::ProgressHelper
          helper Layered::Ui::RansackHelper
          helper Layered::Ui::TagHelper
        end
      end

      # The engine's views are prepended so they beat views shipped by other
      # engines (Devise's own, in particular, which would otherwise win or lose
      # on engine load order alone). The host application's app/views is then
      # prepended back on top, so an application can still eject any engine view
      # by copying it to the matching path - the ordering Rails gives you by
      # default, which a bare prepend would take away.
      initializer "layered-ui-rails.view_paths" do
        ActiveSupport.on_load(:action_controller) do
          prepend_view_path Engine.root.join("app/views")
          prepend_view_path Rails.root.join("app/views")
        end

        ActiveSupport.on_load(:action_mailer) do
          prepend_view_path Engine.root.join("app/views")
          prepend_view_path Rails.root.join("app/views")
        end
      end
    end
  end
end
