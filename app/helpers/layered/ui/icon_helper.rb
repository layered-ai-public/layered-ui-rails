module Layered
  module Ui
    module IconHelper
      # Renders a decorative icon in the theme's foreground colour, so it follows
      # the neutral tint and any token override in both light and dark mode.
      #
      # The asset is used as a mask: only its shape matters, and its own colours
      # are ignored. Use image_tag for a picture that should keep its colours.
      #
      #   l_ui_icon("home", size: :sm)              # layered_ui/icon_home.svg
      #   l_ui_icon("my_icons/star.svg", size: :md) # any asset path
      #
      # The path goes in an inline style, so a Content Security Policy that blocks
      # those also hides an app's own icons. The gem's icons still work, as
      # engine.css finds them by data-icon.
      #
      # Options:
      # - size: :xs, :sm (default), :md, :lg or :xl. Pass nil to size it with a class.
      # - class: extra classes.
      # - Anything else is passed to the span (e.g. data:, style:).
      def l_ui_icon(name, size: :sm, **options)
        name = name.to_s
        bare = !name.match?(/\.(svg|png|webp)\z/i)
        path = bare ? "layered_ui/icon_#{name}.svg" : name
        source = "--l-ui-icon-src: url(#{asset_path(path).to_json})"

        tag.span(
          **options,
          class: ["l-ui-icon", "l-ui-icon--mask", ("l-ui-icon--#{size}" if size), options[:class]],
          style: [source, options[:style]].compact.join("; "),
          data: { **options.fetch(:data, {}), icon: (name if bare) },
          aria: { hidden: true, **options.fetch(:aria, {}) }
        )
      end
    end
  end
end
