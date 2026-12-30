module Layered
  module Ui
    module HeaderHelper
      # The app's name, shown in the header when the app has no logo.
      def l_ui_app_name
        Layered::Ui.app_name.presence || Rails.application.class.module_parent_name.titleize
      end

      def l_ui_theme_toggle
        render "layouts/layered_ui/theme_toggle"
      end

      def l_ui_authentication
        render "layouts/layered_ui/authentication"
      end

      def l_ui_navigation_toggle
        render "layouts/layered_ui/navigation_toggle"
      end

      # The app's own logo file for the theme, or nil when it hasn't added one.
      # The gem doesn't ship a logo.
      def l_ui_logo_image(theme)
        path = "layered_ui/logo_#{theme}.svg"
        return if Rails.application.config.assets.paths.none? { |directory| File.exist?(File.join(directory, path)) }

        image_tag(path, alt: "", class: "l-ui-header__logo l-ui-header__logo--#{theme}")
      end
    end
  end
end
