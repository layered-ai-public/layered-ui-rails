module Layered
  module Ui
    module ProgressHelper
      SIZES = %i[small large].freeze

      # Renders a progress bar. Pass a +value+ for a finite bar that fills to
      # that point; leave it out for an infinite bar, which loops to show that
      # work is under way without saying how much is left.
      #
      #   <%= l_ui_progress label: "Uploading report", value: 40 %>
      #   <%= l_ui_progress label: "Loading results" %>
      #   <%= l_ui_progress label: "Storage used", value: 3, max: 8, show_label: true %>
      #
      # The label is always required: it is the bar's accessible name, whether
      # or not it is shown.
      #
      # Options:
      #   label:      (String)  Accessible name; also the visible label when +show_label+ is set.
      #   value:      (Numeric) Current progress, clamped to 0..max. Omit (nil) for an infinite bar.
      #   max:        (Numeric) Value that counts as complete; defaults to 100.
      #   show_label: (Boolean) Show the label above the bar, with the percentage alongside for a finite bar.
      #   size:       (Symbol)  :small or :large; defaults to the regular height.
      #   **options             Extra HTML attributes for the wrapping <div>.
      def l_ui_progress(label:, value: nil, max: 100, show_label: false, size: nil, **options)
        raise ArgumentError, "max must be greater than 0" unless max.positive?
        raise ArgumentError, "size must be one of #{SIZES.inspect}" if size && !SIZES.include?(size)

        value = value&.clamp(0, max)
        # Rounded, but never to 100% until the work is actually complete.
        percentage = "#{value < max ? [ (value * 100.0 / max).round, 99 ].min : 100}%" if value

        options[:class] = class_names(
          "l-ui-progress",
          ("l-ui-progress--indeterminate" unless value),
          ("l-ui-progress--#{size}" if size),
          options[:class]
        )
        options[:style] = [ options[:style], "--l-ui-progress-value: #{percentage}" ].compact.join("; ") if value

        track_aria = { label: label }
        track_aria.merge!(valuenow: value, valuemin: 0, valuemax: max) if value

        tag.div(**options) do
          safe_join([
            (l_ui_progress_header(label, percentage) if show_label),
            tag.div(tag.div(class: "l-ui-progress__bar"), class: "l-ui-progress__track", role: "progressbar", aria: track_aria)
          ])
        end
      end

      private

      # Hidden from assistive technology: the progressbar already carries the
      # label and value, so reading the header as well would say both twice.
      def l_ui_progress_header(label, percentage)
        tag.div(class: "l-ui-progress__header", aria: { hidden: true }) do
          safe_join([
            tag.span(label, class: "l-ui-progress__label"),
            (tag.span(percentage, class: "l-ui-progress__value") if percentage)
          ])
        end
      end
    end
  end
end
