# Changelog

All notable changes to this project will be documented in this file. This project follows [Semantic Versioning](https://semver.org/).

## [0.31.1] - 2026-12-30

### Changed

- The README, gem description and agent skill describe the components as accessible, with WCAG 2.2 AA as the target, to help you get ready for a manual audit
- The comments in the generated `layered_ui_overrides.css`, and the docs, describe the 0.06 chroma limit as guidance. Check the contrast of the colours you choose

## [0.31.0] - 2026-12-30

### Added

- Neutral tint: set `--l-ui-hue` and `--l-ui-chroma` to tint backgrounds, surfaces, borders, text, icons and primary buttons with one hue, separately for light and dark mode. The default chroma is 0, which leaves the greys as they were.
- `l_ui_icon` helper: draws an icon in the theme's foreground colour, so it follows the tint. The gem's own icons, and local SVGs passed to navigation items, now use it.
- `layouts/layered_ui/head` partial: the engine layout's `<head>` contents, for pages with a layout of their own.
- `Layered::Ui.app_name` and `l_ui_app_name`: the app's name, taken from the Rails application module by default. It's also the page title when `@page_title` isn't set.
- Progress bars (`l-ui-progress`): finite, filling to a value, or infinite, looping to show work is under way. The `l_ui_progress` helper takes a required `label:` (the bar's accessible name), an optional `value:` and `max:` (omit `value` for an infinite bar), `show_label:` to show the label and percentage above the bar, and `size:` (`:small` or `:large`). The infinite bar (`l-ui-progress--indeterminate`) becomes a static striped bar under reduced motion.

### Changed

- **Breaking:** the header shows the app's name until the app adds a logo, and the default icons are a plain dot. The layered.ai logo and icons no longer ship with the gem. See [UPGRADING.md](UPGRADING.md).

## [0.30.0] - 2026-12-03

### Breaking

- `.l-ui-surface` now draws a border instead of a background by default. Add the new `l-ui-surface--filled` modifier to restore the `bg-surface` background (in place of the border). `l-ui-surface--highlighted` is unchanged. See [UPGRADING.md](UPGRADING.md).
- `l-ui-surface--collapsible-highlighted` is removed. Collapsible surfaces take the same background modifiers as any other surface: use `l-ui-surface--collapsible l-ui-surface--highlighted` (or `--filled`).

### Added

- `l-ui-surface--filled` modifier for a surface with the subtle `bg-surface` background in place of the default border.

## [0.29.1] - 2026-12-02

### Fixed

- A modal's text now wraps when the modal is rendered inside an element that sets `white-space: nowrap`, such as a table cell or a tag row. A `<dialog>` inherits `white-space` from its DOM parent, so the body text ran off the edge of the modal on one line. `.l-ui-modal` now resets it.

## [0.29.0] - 2026-12-02

### Added

- A remote `l_ui_combobox` can be repointed after it has connected. Change `data-l-ui--combobox-url-value` on the controller element and the combobox drops the options it fetched from the old address, abandons any request in flight and resets paging, so it offers the new address's options: straight away if the list is open, otherwise the next time it is opened. Selections are left as they are. Previously the new address was ignored until the typed term changed.

## [0.28.2] - 2026-11-12

### Fixed

- Popovers no longer flash in the top-left corner of the screen before moving into place when opened.
- A popover now closes as soon as its trigger is hidden while it's open (e.g. inside a collapsed sidebar or hidden tab panel), rather than staying open or being left in the top-left corner of the screen.
- An open popover now follows the page when Turbo restores the scroll position on back navigation.

## [0.28.1] - 2026-10-28

### Fixed

- A single-select `l_ui_combobox` no longer shows its placeholder once a value is chosen. The placeholder stayed visible beside the token and read as a second value. It is now transparent while a token is selected; multi-select comboboxes are unchanged.

## [0.28.0] - 2026-10-25

### Added

- `--button-danger-bg` sets the background of `.l-ui-button--danger`. It defaults to `--danger` in light mode and a deeper red in dark mode.
- `--button-outline-danger-text` sets the label colour of `.l-ui-button--outline-danger`. It defaults to `--foreground` in light mode and white in dark mode.

### Changed

- Danger buttons are easier to read in dark mode. The solid button's label is now white on a deeper red (6.1:1), rather than near-black on a bright red. The outline button's label is white in dark mode and the default text colour in light mode; its border stays red. If you override `--danger` to recolour solid danger buttons, set `--button-danger-bg` instead.

## [0.27.2] - 2026-10-05

### Fixed

- `.l-ui-checkbox` no longer shrinks beside a long label. It sat in a flex row with nothing stopping it shrinking, so a label that wrapped squeezed the box below 24px and checkboxes in one form came out at different sizes. It is now `shrink-0`.

## [0.27.1] - 2026-10-04

### Fixed

- Top-level navigation items are now spaced like the items inside a section. `.l-ui-navigation__links` used a 2px gap against a section's 8px; both now use 8px. The extra `mt-2` between adjacent `.l-ui-navigation__section`s is gone, so sections sit the same 8px apart.

## [0.27.0] - 2026-09-20

### Added

- `l_ui_search_form` can search as you type. Pass `live: true` with a `turbo_frame:` and the field debounces a submit as it changes. Each search replaces the history entry, so Back leaves the collection rather than replaying the term letter by letter, and the URL still carries the term. It is opt-in rather than inferred from `turbo_frame:`, which only says where a response lands; `live: true` without a frame raises.
- `count:` announces the size of the result set after each search. Without it, a screen reader is told nothing when results change - so `live: true` with no `count:` logs a warning in development.
- `min_chars:` holds a search back until the term is worth asking about.
- Both describe typing, so passing either alongside `live: false` raises rather than being quietly dropped.
- A live search form is a `search` landmark, labelled from `label:`.
- `page_param:` names the collection's Pagy page key, which is reset when a search carries other collections' params across a submit. It was previously guessed from the Ransack `search_key`, which nothing enforces.
- `l_ui_search_control` renders the control - field, clear button and submit - on its own, for a caller building the row by hand. It defaults to `live: false`, and its `clear:` follows `live:`, since a hand-built form may not carry the controller; pass `clear: true` for one that does but should not submit as you type.

### Fixed

- The clear button keeps up with the field on a form that does not search as you type.
- A response no longer pulls focus back into the search field, which dragged back a user who had tabbed elsewhere while it was in flight (WCAG 3.2.5). Focus is taken back only when the render left it nowhere.
- Clearing the field no longer risks the old term coming back from a response still in flight.
- The result count is announced against the term it actually counted, not one typed since.
- The caret survives the frame render that answers a search, so a typed word is never interrupted mid-letter.

### Changed

- **Breaking.** `clear:` now means a clear button built into the field's trailing edge, shown only once there is something to clear, and Escape clears the field too. The separate outline clear button beside the form is **gone**, along with its "requires an explicit `url:`" error. It defaults to on whenever `turbo_frame:` is given - it follows the `l-ui--search-form` controller, which goes on every framed form - so a framed form gains a clear button it did not have; pass `clear: false` to omit it, or a string to name it. `clear:` without a frame now raises, since there is then no controller to drive it.
- `button:` now defaults to `nil` rather than `"Search"`. A form that submits when asked to still renders a visible button, so existing call sites are unchanged; in live mode the submit is present but neither seen nor tabbed to - Enter and a browser with no JavaScript submit through it. Pass a string to name it.

## [0.26.0] - 2026-09-19

### Added

- `--danger-foreground`: the text and icon colour on a solid danger button, split out of the hard-coded `text-white` on `.l-ui-button--danger`. It mirrors the way `--accent-foreground` pairs with `--accent` - white in light mode (7.47:1 on `#A71B1B`), near-black in dark mode (4.75:1 on `#F04242`). The previous white label in dark mode gave 3.78:1, short of the 4.5:1 WCAG 2.2 AA needs for the button's 14px text.

### Changed

- Bare-link prose styling carries zero specificity: the selector on `.l-ui-page` and `.l-ui-panel__body` descendant links is now wrapped in `:where()`. It is a default, so a single host-app class overrides it by ordinary cascade order, with no `!important` and no specificity games. The `focus-ring` state styles still carry the specificity of their own `:focus-visible` pseudo-class.
- Breaking: a host that overrides `--danger` to a darker red in dark mode now gets the near-black label from `--danger-foreground`, and should set `--danger-foreground: oklch(1 0 0)` to restore white.

## [0.25.1] - 2026-08-28

### Fixed

- A popover no longer clips its content. `[popover]` takes `overflow: auto` from the UA stylesheet, which made the panel a scroll container; since the panel is `height: fit-content`, an absolutely positioned child never counted towards its height and so was cut off - a combobox inside a popover showed a listbox clipped to the height of its own label and input. `.l-ui-popover` now sets `overflow: visible`, and a popover that genuinely needs to scroll can set its own `max-height` and `overflow-y`.

## [0.25.0] - 2026-08-23

### Added

- `:combobox` as a form field type: a field declared `as: :combobox` renders through `l_ui_combobox`, so a form gets type-ahead filtering and token selections without dropping out to the helper by hand. The field renders its own label and hint, defaults its selection to the record's current value, and takes the field's error element into the input's `aria-describedby`. Whether the control is multiple is inferred from the attribute - an `_ids` writer, or an array column - so the same declaration posts the same shape on a new record and on an edit; pass `multiple:` to override it.
- Field options are checked as the field is normalised, so a key the combobox cannot take names itself instead of raising "unknown keyword" mid-render. `:prompt` and `:include_blank` (carried over from `as: :select`) raise too, pointing at `placeholder:` and noting that a combobox with no selection is already blank. A remote (`url:`) field cannot look up the label of a value the record already holds, so that case raises with a pointer to `selected:`.

## [0.24.0] - 2026-08-22

### Added

- Devise account settings: Devise's `registrations#edit` is styled as a Settings screen at `/users/edit`, with the account details under an "Account" tab. A signed-in user can change their email (and their name, if the model has one), set a new password, or cancel their account - all of it confirmed with the current password, as Devise expects. If your user model has a `name` attribute, permit it for `:account_update` as well as `:sign_up`. Link to the screen with `l_ui_edit_registration_path`, and use `l_ui_settings_screen?` to keep application chrome that a layout otherwise strips from Devise views.
- Sidebar account menu: the signed-in user's name and email in the sidebar are now a menu button opening a popover holding Settings and Logout, replacing the standalone logout button. The menu is sized to the sidebar's inner column so it lines up with the name and email, and only the entries whose Devise routes exist are rendered.
- Ejecting a view: any engine view can be replaced by copying it to the matching path in your application - `app/views/devise/registrations/edit.html.erb` takes over the Settings screen, `app/views/layouts/layered_ui/_navigation.html.erb` the sidebar - with no configuration. The engine's views are still prepended so they beat Devise's own, but your `app/views` is prepended back on top, restoring the precedence Rails gives you by default. Note that `bin/rails generate devise:views` generates *every* Devise view, so it replaces the whole styled set rather than the one you meant to change. See `UPGRADING.md`.
- `--l-ui-navigation-width`: the sidebar navigation width (default 256px), previously hard-coded, now overridable alongside the other layout tokens.

### Fixed

- Devise form fields are scoped to the mapping rather than the model, so an app whose mapping name differs from its model (`devise_for :members, class_name: "User"`) submits parameters under the name Devise looks for. Previously the fields were named after the model, and nothing the user typed reached the controller.
- Field hints on the Devise views carry an id and are referenced by their input's `aria-describedby` (assembled by the new `l_ui_field_describedby` helper), so a screen reader announces the password length requirement along with the field instead of leaving it unlinked.
- The "Need assistance?" heading on the Devise views is rendered only when at least one of the links beneath it is. Previously it appeared whenever the matching Devise modules were enabled, so a page whose only link was suppressed showed a heading over nothing.

### Changed

- Logout has moved out of the sidebar into the account menu. A host that targeted the sidebar's `l-ui-button--outline-danger` logout button, in CSS or in a system test, will need to look inside `l-ui-navigation__user-popover` instead.

## [0.23.0] - 2026-08-22

### Added

- Combobox: a token select (`l-ui-combobox`) - a text input with type-ahead filtering whose selections become removable tags, in the style of an email recipient field. Built on the ARIA combobox pattern (a `role="combobox"` input owning a `role="listbox"` popup, with the highlight following `aria-activedescendant` so focus stays in the input), with no third-party select library. The `l_ui_combobox` helper renders the whole control and its ARIA wiring; the new `l-ui--combobox` Stimulus controller drives it. Selections carry their own hidden inputs, so it submits with an ordinary form post.
- Combobox options: `multiple: false` for a one-of-many control; `create:` (with `create_name:`) to add a term that matches no option, posting new values under their own parameter so the server never has to guess whether a value is a record's ID or free text; `reorder:` for move controls and mouse dragging, the buttons being the accessible path WCAG 2.2 SC 2.5.7 requires; and `text:` to reword or translate every string the control shows, using Rails' own `%{name}` placeholders.
- Combobox remote options: pass `url:` and the options are fetched from that endpoint as the user types, for collections too large to send with the page. Requests are debounced and an overtaken response is discarded, `min_chars:` sets how much has to be typed first, and matches load a page at a time - reaching the end of the list appends the next page, by scrolling to its foot or by pressing Down on its last option, so the keyboard is not capped at the first page. A note under the options says how far into the matches the list has got; a request in flight shows a spinner after a short delay, so a quick answer never flashes one.
- `Layered::Ui::ComboboxOptions`: a controller concern building the JSON a remote combobox expects, so the endpoint is a couple of lines. `l_ui_combobox_options(scope, label:, search:)` reads `term` and `page` from the query string and answers with `{ options: [{ label:, value: }], page:, pages:, count: }`, searching with Ransack and paging with Pagy when they are available and falling back to a plain `LIKE` with `limit`/`offset` when they are not. Endpoints stay ordinary actions in the host app, scoped and authorised as any index is.
- `Layered::Ui.devise_scope`: the Devise mapping the header and sidebar link to, so an app that scopes authentication to something other than `:user` (`devise_for :members`) gets the right registration, session and logout paths. Defaults to `:user`.

## [0.22.0] - 2026-07-10

### Added

- Floating table actions: pass `floating_actions: true` to `l_ui_table` (or add `l-ui-table--floating-actions` to a hand-written table) to pin the actions column to the right-hand edge of the scroll container, so row actions stay visible while the table scrolls horizontally. The pinned cells sit on a solid background with a faded leading edge, and the container gains scroll padding so focused cells scroll clear of the pinned column.
- Scroll hint: the new `l-ui--scroll-hint` Stimulus controller and `l-ui-scroll-hint` wrapper fade the clipped edges of a horizontal scroller while more content is available in that direction. While the scroller overflows it is made keyboard-focusable so the region stays keyboard-scrollable. `l_ui_table` wraps every table in a scroll hint automatically; wrap hand-written tables (or any other horizontal scroller) yourself.
- Popover `open:` option: `l_ui_popover(open: true)` (and `t.popover(open: true)` on a tag) opens the popover as soon as its Stimulus controller connects, shown and positioned in the same task so it never paints unpositioned - useful for re-opening a filter popover after a form submission re-renders the page.
- `l-ui-tag-row`: the canonical container for a row of tags plus any trailing actions (e.g. a filter bar) - a wrapping flex row with a gap, so tags move onto new lines on narrow screens instead of overflowing.
- Tag truncation: a tag never grows past its container, and label segments wrap their content in the new `l-ui-tag__label` so long labels truncate with an ellipsis instead of overflowing. The `l_ui_tag` helper renders the wrapper automatically; add it yourself in hand-written markup.

## [0.21.0] - 2026-07-09

### Added

- Tags: interactive tags (`l-ui-tag`), such as email recipients or active filters. Visually related to badges but a distinct control: a badge is a static styled span, while a tag is a container whose segments - `l-ui-tag__text` (static label), `l-ui-tag__button` (button or link label), and `l-ui-tag__remove` (trailing ✕ link or button) - are separately interactive, each carrying its share of the tag's padding so every part is a hit target. Takes the same subtle corner radius as a badge by default, with `l-ui-tag--rounded` for a pill shape (matching `l-ui-badge--rounded`). The `l_ui_tag` helper builds the tag from builder calls (`t.text`, `t.button`, `t.link`, `t.remove`, `t.popover`) and takes a `rounded:` option; declaring `t.popover` makes the whole tag the popover's placement target and wires button segments to open it via `popovertarget`. The default `t.remove` control is a filled x-circle.
- `icon_close_circle.svg` (a filled circle with a cross knocked out) added to the bundled icon set, used by the tag remove control and available as a general-purpose icon.

## [0.20.0] - 2026-07-08

### Added

- Popovers: floating panels anchored to a trigger button, built on the native HTML `popover` attribute. Showing, hiding, light-dismiss (outside click), and Escape-to-close are all handled by the browser; the new `l-ui--popover` Stimulus controller only computes placement, flipping to the opposite side if the preferred side would overflow the viewport. Use the `l_ui_popover` helper (options: `id:`, `placement:` of `:top`/`:bottom`/`:left`/`:right`, `align:` of `:start`/`:end`, `container:`) with `p.trigger` for the button, or wire the `l-ui-popover` class and controller targets by hand for full control over markup.
- Popover menus: `l-ui-popover__menu`, `l-ui-popover__menu-item`, `l-ui-popover__menu-item--danger`, and `l-ui-popover__menu-divider` style a list of actions inside a popover - e.g. a "more" menu on a table row via `l_ui_table`'s `actions:` proc. Give an icon-only trigger an `aria-label` so it has an accessible name.
- `icon_more.svg` (vertical ellipsis) added to the bundled icon set, for "more actions" popover triggers.

### Changed

- Navigation items now show a `surface` background on hover, matching the hover treatment of other menu rows. The active item keeps its highlighted background on hover.
- The overrides generator now stamps the gem version it was generated from into the overrides file's header comment.

## [0.19.0] - 2026-06-15

### Added

- `l-ui-hero`: a full-bleed marketing hero for the top of a landing page, with `__inner`, `__title`, `__title-accent` (gradient-clipped emphasis span), `__subtitle`, and `__actions`. Pair the section with `l-ui-bleed` and the body with `l-ui-body--glass-header` + `l-ui-body--flush-top` to sit flush to the viewport top behind the glass header. Ships with a default light/dark background driven by the `--l-ui-hero-image` token (override globally, per-hero inline, or set to `none`); supply per-page art with the optional `l-ui-hero__media`/`__media-img` layer (`--light`/`--dark` variants for theme-aware `<img>` loading).
- `l-ui-card`: a content card in two composable styles - the base bordered card plus `l-ui-card--gradient` for a soft tint fill behind the same border - with `__eyebrow`, `__title`, `__icon` (masked, set `--l-ui-icon-src` inline), and `__body`. Colour comes from a separate tint slot, so style and colour compose independently; a plain `l-ui-card` falls back to neutral `--border`/`--foreground`.
- Decorative tint palette: `l-ui-tint-1` … `l-ui-tint-5` set the shared `--l-ui-tint-border`/`-foreground`/`-from`/`-to` role variables that tint-aware controls (such as the card) read. The palette is categorical and independent of the brand `--accent`; slot numbers are palette positions, not fixed hues, and each slot's `--l-ui-tint-N-*` tokens can be re-skinned in the overrides file (light and dark).
- `l-ui-logo-block`: a responsive "trusted by" / "works with" strip with `__item`, `__logo`, and `__logo--wordmark`. Logos are normalised to a common height and flattened to a single tone (black in light, white in dark); wraps three-up on small screens and spreads to one row from `md` up.
- `l-ui-heading--section`: an opt-in bottom divider that can be added to any heading to separate a section from the content above it, without changing the heading level.
- The overrides generator now scaffolds commented-out `--l-ui-hero-image` and `--l-ui-tint-*` token blocks (light and dark) so hosts can re-skin the hero background and tint palette. Pass `--force` to `layered:ui:create_overrides` to regenerate an existing overrides file and pick up the new scaffolding (this overwrites the file, so back up your customisations first).

### Breaking

- Headings (`h1`-`h4`) now set type scale and weight only and carry no divider by default. Previously `h2` rendered a bottom border; the divider is now opt-in via `l-ui-heading--section`. This lets the heading level be chosen for document structure alone (e.g. an `h2` inside a panel header or hero) without an unwanted rule. Add `l-ui-heading--section` to any `h2` that should keep its previous divider. See `UPGRADING.md`.

## [0.18.4] - 2026-06-14

### Added

- `l_ui_add_body_class(*modifiers)` helper for registering `<body>` modifier classes. Calls accumulate across templates and layouts, so a shared layout and an individual page can each contribute modifiers without clobbering one another; the result is deduplicated and space-joined.

### Changed

- The engine layout now builds its `<body>` class via `l_ui_add_body_class` instead of `content_for :l_ui_body_class`. The legacy `content_for :l_ui_body_class` is still honoured as a temporary bridge but is deprecated; migrate to `l_ui_add_body_class`.

## [0.18.3] - 2026-06-08

### Added

- `l-ui-page__contained--no-gutter`: opts the contained column out of the page gutter. The column runs flush to the page edge while narrower than `--l-ui-contained-width`, then centres and caps once there is room - useful for tables, media, or full-width cards that should run edge-to-edge on small screens without losing the cap on large ones.

### Changed

- The page gutter is now owned by the `.l-ui-page` and `.l-ui-header-container` shells, with the contained header and `.l-ui-page__contained` capping their inner content within that gutter the same way. Header and contained page content now align by construction at every width. The horizontal padding moved from `.l-ui-header` to `.l-ui-header-container`; the header's bottom border still spans edge to edge.

## [0.18.2] - 2026-06-08

### Added

- `--l-ui-contained-width` token (default `80rem`) and `l-ui-page__contained`, a centred content column capped at that width. The contained header (`l-ui-body--header-contained`) now reads the same token, so header and page content align and can be moved together with a single override.
- `l-ui-body--glass-header`: glass header (translucent background plus backdrop blur, dropping the solid bottom border) so page content scrolls beneath it.
- `l-ui-body--flush-top`: zeroes the page's top padding so the first section sits flush at the top of the viewport, behind the header. Pair with `l-ui-body--glass-header` (content shows through the frosted header) or `l-ui-body--hide-header` for full-bleed heroes.

## [0.18.1] - 2026-06-07

### Added

- Small icon buttons: combining `l-ui-button--icon` with `l-ui-button--small` now renders a 32px square (still above the WCAG 2.2 AA 24px target-size minimum) instead of stretching to 44px wide, since `--small` previously only shrank the height. The panel close button now uses this variant.
- Documented the icons bundled with the gem and clarified `icon:` usage: the name resolves to `layered_ui/icon_NAME.svg`, and an unknown name raises `Propshaft::MissingAssetError`. Added an "Available icons" section to the dummy app showing the general-purpose set (internal-UI chrome icons are not usable via `icon:`).

### Changed

- Navigation sub-sections now animate open by transitioning height from 0 to their natural height, replacing the per-item slide keyframe animation. Respects `prefers-reduced-motion`.

### Fixed

- Navigation section chevron no longer animates when restoring its saved open/closed state on page load; it now renders in position.

## [0.18.0] - 2026-06-07

### Fixed

- Primary-button icons (e.g. the panel hide button) are now painted from the `--button-primary-icon` token via a CSS mask instead of a binary `invert` filter. `invert` could only ever produce black or white, so accents with a non-white foreground rendered the wrong colour and had to be patched out downstream with `filter: none`. Any accent foreground now works in both themes; the downstream override can be removed.

### Added

- `--l-ui-gutter` custom property (default `1rem`) now drives the page's horizontal and bottom padding, shared with `.l-ui-header` so the two always align. Override it on a container to retune the gutter in one place.
- `.l-ui-bleed` utility to take a child element edge-to-edge by cancelling the current page gutter (e.g. a full-bleed hero), with no negative-margin guesswork.

### Breaking

- `l-ui-page__width-constrained` renamed to `l-ui-page__narrow`. The old name read as a general page-width container, but it is a narrow ~384px column for any compact, centred content (the auth pages are one use). See `UPGRADING.md`.
- Install flow: the engine's CSS is now served directly from the gem using [tailwindcss-rails' engine support](https://github.com/rails/tailwindcss-rails#rails-engines-support-experimental) instead of being copied into the host app. The install generator no longer creates `app/assets/tailwind/layered_ui.css`; instead it adds `@import "../builds/tailwind/layered_ui";` to your `application.css`. The CSS now stays in sync with the installed gem version automatically - no need to re-run the generator after upgrading.

### Changed

- The engine layout now links the compiled Tailwind build explicitly (`stylesheet_link_tag "tailwind"`) rather than the `:app` bundle, matching tailwindcss-rails' own convention and avoiding a stray link to the engine's intermediate build file.
- Moved the engine's source stylesheet from `app/assets/tailwind/layered/ui/styles.css` to `app/assets/tailwind/layered_ui/engine.css` (the path tailwindcss-rails' engine support expects).

### Removed

- `CopyAssetsGenerator` (`layered:ui:copy_assets`), which copied the engine CSS into the host app. It is replaced by the engine-support import above.

### Migration

Re-run `bin/rails generate layered:ui:install` (it adds the new import without duplicating existing ones), then delete the now-unused copied file at `app/assets/tailwind/layered_ui.css` and remove its `@import "./layered_ui";` line from `application.css`. Your `layered_ui_overrides.css` and any customisations are unaffected.

## [0.17.0] - 2026-05-19

### Added

- `header_actions` helper for inserting custom action buttons into the layout header, alongside the existing authentication/theme/navigation toggles
- Header partial split into `_authentication`, `_navigation_toggle`, and `_theme_toggle` sub-partials
- Expanded `l_ui_form` field types: `tel`, `url`, `search`, `time`, `month`, `week`, `color`, `range`, and `file`
- `multipart:` option on `l_ui_form` to override the form's multipart encoding (auto-detected from `:file` fields otherwise)
- `prompt:` field option on `:select` fields in `l_ui_form`, shown as the first option and only selectable when no value is set; suppresses the default blank option

## [0.16.1] - 2026-05-16

### Fixed

- Modal body height collapsing to zero in Safari when the dialog used `h-fit`

## [0.16.0] - 2026-05-16

### Added

- `l_ui_modal` helper with external-trigger support for declaratively rendering modal dialogs
- `l-ui-header--contained` modifier and a yield slot for header links
- `submit:` option on `l_ui_form` to override the submit button text (defaults to "Create" for new records, "Save" for persisted)

### Changed

- Header links now left-aligned
- Navigation container right border restored at `md` and above; panel container left border restored
- Modal backdrop now tinted in addition to the existing blur (foreground at 25% in light mode, background at 60% in dark mode)
- Active navigation items now round on all four corners (`rounded-sm`) rather than the left only
- Panel close button now uses `l-ui-button--primary` instead of `l-ui-button--outline`
- Icons inside `l-ui-button--primary` now invert in light mode and stay un-inverted in dark mode, so they always contrast against the accent-coloured button background

## [0.15.0] - 2026-05-11

### Breaking

- `l-ui-panel__close-button` modifier removed; the panel close button is now an `l-ui-button--outline l-ui-button--icon`
- Navigation width increased from 240px to 256px (affects `NAV_WIDTH` consumers and the panel resize minimum width)

### Added

- `icon_panel_close.svg` asset for the panel close button

### Changed

- Borders removed from navigation container (right and top), navigation user block, panel container (left edge), and panel header
- `h2` elements now have a bottom border for stronger visual separation
- Table cell padding evened out to `p-2`
- Panel header padding adjusted (`p-4 pb-0`) and header button gap increased to `gap-4`
- Modal backdrop click detection now uses the dialog's bounding rect, so clicks on the dialog's own padding no longer close it
- Navigation item corners rounded on the left only (`rounded-l-sm`)

## [0.14.0] - 2026-05-10

### Breaking

- Strict BEM across all components - modifiers no longer carry their base styles. Every modifier (e.g. `l-ui-button--primary`, `l-ui-surface--highlighted`, `l-ui-tabs__tab--active`, `l-ui-navigation__item--active`, `l-ui-table__cell--primary`, `l-ui-message--sent`, `l-ui-page--with-navigation`) must now be paired with its base class.
- Several misnamed modifiers renamed to reflect their actual role: `l-ui-page--vertically-centered` → `l-ui-page__vertically-centered`, `l-ui-page--width-constrained` → `l-ui-page__width-constrained`, `l-ui-label--checkbox` → `l-ui-checkbox-container__label`, `l-ui-stream-fade-word` → `l-ui-stream-fade__word`, `l-ui-select-wrapper` → `l-ui-select-container`, `l-ui-button--panel-close` → `l-ui-panel__close-button`
- Bare `<a>`/`<button>` elements inside `l-ui-table__cell--action` are no longer auto-styled; add `l-ui-table__action` explicitly
- `l-ui--mr-2` utility class removed

### Added

- `l-ui-table__action` element class (with `--danger` modifier) for action links/buttons inside `l-ui-table__cell--action`
- `l-ui-checkbox` class as an explicit hook for checkbox inputs inside `l-ui-checkbox-container`

### Changed

- Navigation drawer close animation now matches the panel (300ms transform) and no longer snaps via a `visibility` toggle
- Navigation container right border removed; desktop nav links lose their right padding
- CSS `@apply` formatting convention adopted Prettier Tailwind plugin group order (layout → sizing → spacing → typography → backgrounds → borders → effects → transitions → interactivity); all multi-line blocks reordered to comply
- Default table action examples and `l_ui_table` helper now render small outline buttons

## [0.13.0] - 2026-05-09

### Breaking

- Responsive margin-top utilities `l-ui-mt-sm`/`md`/`lg`/`xl`/`2xl` removed in favour of the fixed scale. Migration: `sm` → `mt-2`, `md` → `mt-3`, `lg` → `mt-4`, `xl` → `mt-6`, `2xl` → `mt-8`. The BEM migration prompt has been updated with the mapping

### Added

- Fixed-scale margin utilities `l-ui-mt-2`, `l-ui-mt-3`, and `l-ui-mt-6`
- Default underline/focus link styling on `l-ui-panel__body a` (matches `l-ui-page a`)

### Changed

- `pre.l-ui-surface` margin reset moved into `@layer base` so call-site Tailwind spacing utilities (e.g. `mt-4`) reliably override the browser default

## [0.12.0] - 2026-05-08

### Added

- `l-ui-button--small` modifier for a compact 32px-tall button variant (combine with any button colour variant)
- `l-ui-icon--xs` icon size (16px) alongside existing `--sm`/`--md`/`--lg`

### Changed

- Header navigation spacing tightened: `.l-ui-header__navigation` now uses `gap-4`, and the theme toggle absorbs the trailing `-mr-3`
- Default `Register`/`Login` header buttons use `l-ui-button--outline`/`--primary` with `l-ui-button--small`
- `l-ui-stream-fade` animation is now opacity-only (no Y-axis translation)

## [0.11.0] - 2026-05-07

### Added

- `l-ui-stream-fade` animation classes for fading in streamed chat output token-by-token
- `:password` form field type support in `l_ui_form` for `password_field` inputs via `as: :password`

### Changed

- Form fields now have an explicit background colour

## [0.10.0] - 2026-05-03

### Breaking

- Minimum Ruby version raised to 3.3.0 (Ruby 3.2 is EOL). CI matrix now tests against Ruby 3.3, 3.4, and 4.0

### Added

- Nested navigation: `l_ui_navigation_section` helper for collapsible sidebar sections, backed by an `l-ui--navigation-section` Stimulus controller and `l-ui-navigation__section`/`__toggle`/`__items` styles
- Optional `icon:` / `icon_path:` / `icon_html:` arguments on `l_ui_navigation_item` and `l_ui_navigation_section` to render an icon alongside the label; ships with a default `icon_home.svg` as an example
- `row_id:` option on `l_ui_table` to set a stable DOM id on each row (useful for Turbo Stream targeting)

## [0.9.0] - 2026-04-26

### Added

- `l_ui_title_bar` helper for page title bars with optional actions
- `l-ui-hr` class for styled horizontal rules
- `color-scheme` CSS property set to match the active theme so native form controls (date pickers, scrollbars, etc.) render with matching light/dark styling

### Changed

- Navigation and panel controllers share an extracted `scroll_lock` utility module
- Checkbox and radio inputs use a pointer cursor
- Scroll-to-bottom button is centred and has a faint shadow
- Form submit label shortened from "Save changes" to "Save"

## [0.8.0] - 2026-04-24

### Breaking

- Theme tokens migrated from HSL channels (`220 80% 55%`) to full `oklch()` values for perceptually uniform mixing. `@theme` now references the vars directly instead of wrapping them in `hsl()`. Existing overrides files need to be updated: replace `hue sat% lightness%` with the equivalent `oklch(L C H)` value (or any valid CSS color - `#hex`, `rgb()`, and keywords all work now).

### Changed

- `layered:ui:create_overrides` generator and token documentation (`SKILL.md`, `references/CSS.md`, `README.md`, dummy app colour/head pages) updated to reflect the new `oklch()` format.

## [0.7.0] - 2026-04-23

### Added

- `--button-primary-icon` Tier 2 token for filled icon buttons (e.g. `l-ui-panel__button`, `l-ui-scroll-to-bottom`). Defaults to `--button-primary-text`; override to recolor icons independently of button text.
- Inline SVG default for the panel toggle button icon - inherits `currentColor` so it picks up `--button-primary-icon`. Per-request `@l_ui_panel_icon_light_url` / `@l_ui_panel_icon_dark_url` still replace the default image, and each theme falls back to the inline SVG independently when its variable is unset.
- Documentation of the HSL-channel format for theme tokens (space-separated channels such as `220 80% 55%`) in `SKILL.md`, `references/CSS.md`, and the overrides generator, with a pointer to a hex/rgb converter.

### Changed

- `l-ui-scroll-to-bottom` now bakes the chevron-down icon into CSS via `mask-image` (with `-webkit-mask` prefixes and a URL-encoded SVG for Safari compatibility) and colours it with `--button-primary-icon`. Host markup is a plain empty `<button class="l-ui-scroll-to-bottom" aria-label="...">` - no inner `<svg>`/`<img>` required.

### Removed

- Static-file panel icon overrides (`panel_icon_light.svg`, `panel_icon_dark.svg` in `app/assets/images/layered_ui/`). Use `@l_ui_panel_icon_light_url` / `@l_ui_panel_icon_dark_url` instance variables to supply a custom image.

## [0.6.0] - 2026-04-19

### Added

- `rewriteLink` action on `l-ui--search-form` controller to preserve URL params in pagination links across Turbo Frames
- Paginated Ransack demo in the dummy app with scoped `page_key` params
- Thin scrollbars on all scrollable elements within `l-ui-body` (for Windows compatibility)
- `--button-primary-bg` and `--button-primary-text` tokens documented as independently overridable (e.g. pink accent with white button text in dark mode)

### Changed

- Renamed `PaginationHelper` to `PagyHelper` to match the underlying gem
- Renamed `--surface-active` to `--surface-highlighted` (and all related CSS classes: `l-ui-surface--active` to `l-ui-surface--highlighted`, `l-ui-surface--collapsible-active` to `l-ui-surface--collapsible-highlighted`)
- Scoped page params (e.g. `users_page`) are now reset when a Ransack search or sort submits, returning to page 1
- Floating icon buttons (`l-ui-panel__button`, `l-ui-scroll-to-bottom`) now use solid `bg-button-primary-bg` instead of semi-transparent with shadow
- Navigation backdrop uses blur-only effect instead of a color overlay
- Navigation secondary border changed from `border-surface` to `border-border`
- Dummy app uses default Devise routes instead of custom path names
- Agent skill section moved higher in README and dummy app home page
- Documentation clarifies that `content_for` blocks must appear above the layout render call
- Color token documentation reorganised into Tier 1 (accent) and Tier 2 (full palette)

### Removed

- `--backdrop` CSS custom property - backdrops now use blur-only styling

## [0.5.0] - 2026-04-19

### Added

- `l-ui-form__actions` CSS class for right-aligned form action buttons that stack full-width on mobile
- `l_ui_format_datetime` helper for consistent date/time formatting in table cells

### Changed

- Collapsible surface padding moved from container to summary/content elements for better open/closed spacing
- `.l-ui-surface__summary` now prevents text selection with `select-none`
- Markdown `pre` background changed from `bg-surface-active` to `bg-surface`
- `l-ui-button--danger` is now a standalone variant (no longer requires a base button class)
- `l_ui_table` now requires a `render:` proc on every column - the helper no longer auto-extracts values via `public_send`/hash access or auto-formats dates
- `l_ui_table` no longer renders with an implicit top margin - wrap in a utility class if spacing is needed
- `l_ui_form` submit button now uses `l-ui-form__actions` wrapper for right-aligned, mobile-responsive layout
- `l-ui-form` no longer renders with an implicit top margin - wrap in a utility class if spacing is needed
- Disabled button styling is now automatic via the `disabled` HTML attribute on any button variant - no extra class needed

### Removed

- `l-ui-button--disabled` modifier class - use the `disabled` HTML attribute instead

## [0.4.0] - 2026-04-14

### Added

- Agent skill for AI coding agents
- `layered:ui:install_agent_skill` generator for project-scoped skill install
- Global install script (`install-skill.sh`) for cross-project skill availability
- Breadcrumbs helper (`l_ui_breadcrumbs`, `l_ui_breadcrumb_item`) for hierarchical navigation
- Inline dark mode script in layout `<head>` to prevent white flash on page reload
- Breadcrumbs added to all dummy app documentation pages with "Home" as the new root item

### Changed

- Default page link underline uses `decoration-foreground-muted/60` for subtler appearance
- Table action buttons no longer have underlines; danger actions use `decoration-danger/60`

## [0.3.0] - 2026-04-11

### Added

- Optional Ransack search helper (`l_ui_search_form`) with styled search form wrapping Ransack's `search_form_for`
- Sort link helper (`l_ui_sort_link`) with styled header cells wrapping Ransack's `sort_link`
- Stimulus controller (`l-ui--search-form`) for clear button and Turbo Frame targeting
- Support for multiple independent Ransack collections on a single page using Turbo Frames and `search_key`
- Graceful degradation when Ransack is not installed (visible warning in development, silent fallback in production)
- Ransack integration documentation and search helper API reference pages in the dummy app

### Changed

- Updated gem description and summary to clarify that the engine is built on Tailwind CSS and integrates with Devise, Pagy, and Ransack

## [0.2.5] - 2026-04-09

### Changed

- Reduced form field text size from `text-base` (16px) to `text-sm` (14px) on desktop; remains 16px on mobile to prevent iOS auto-zoom
- Increased form hint text size from `text-xs` (12px) to `text-sm` (14px)

## [0.2.4] - 2026-04-06

### Added

- YouTube social icon SVG bundled in the gem

## [0.2.3] - 2026-04-06

### Added

- Social icon SVGs (globe, GitHub, X, LinkedIn, Discord, mail) bundled in the gem for reuse by host apps

### Fixed

- Pagy pagination links still showing underline despite previous fix - broadened page link exclusion to all `l-ui-` classes and added explicit `no-underline` to pagination items

## [0.2.2] - 2026-04-03

### Added

- Collapsible surface variants (`.l-ui-surface--collapsible`, `.l-ui-surface--collapsible-active`) using native `<details>`/`<summary>` for accessible disclosure
- `.l-ui-surface--sm` compact surface variant with smaller padding and summary text
- `h4` base style (Manrope bold, `text-sm`)

### Changed

- Form inputs now use 16px (`text-base`) font size by default, preventing Safari auto-zoom on iOS without relying on a `!important` hack

### Fixed

- Pagination links no longer inherit underline from global page link styles
- CSS `@apply` ordering now follows the documented convention (layout, spacing, typography, colours, effects) in `code`, `tabs__tab`, and `l-ui-scroll-to-bottom`

## [0.2.1] - 2026-04-01

### Changed

- `tailwindcss-rails` promoted from development dependency to runtime dependency
- `layered:ui:create_overrides` generator Tier 3 section now includes commented examples for `.l-ui-header__logo` and `.l-ui-header__icon` size overrides
- Documentation for logo and icon styling overrides, pointing to `layered_ui_overrides.css`

## [0.2.0] - 2026-03-31

### Added

- `yield :l_ui_head` in the engine layout `<head>`, allowing host apps to inject content (e.g. dynamic theme token overrides) via `content_for`
- `yield :l_ui_logo_light`, `:l_ui_logo_dark` in the header, allowing host apps to inject custom logos via `content_for`
- `@l_ui_icon_light_url`, `@l_ui_icon_dark_url`, `@l_ui_apple_touch_icon_url`, `@l_ui_panel_icon_light_url`, `@l_ui_panel_icon_dark_url` instance variables for per-request icon overrides
- `pre.l-ui-surface` style for preformatted code blocks

### Changed

- Panel toggle icon override now uses `@l_ui_panel_icon_light_url` and `@l_ui_panel_icon_dark_url` instance variables, replacing `content_for :l_ui_panel_icon_light` and `:l_ui_panel_icon_dark`

### Removed

- `content_for :l_ui_panel_icon_light` and `content_for :l_ui_panel_icon_dark` - use `@l_ui_panel_icon_light_url` and `@l_ui_panel_icon_dark_url` instance variables instead

## [0.1.4] - 2026-03-25

### Added

- `yield :l_ui_body_class` in the engine layout body tag, allowing host apps to pass modifier classes via `content_for`
- `l-ui-body--always-show-navigation` modifier pins the navigation as a persistent sidebar on desktop (suitable for admin layouts)
- `l-ui-body--hide-header` modifier hides the header and collapses its reserved space
- Disabled state styles for all button variants

### Changed

- New default: Navigation is now off-canvas on all screen sizes, toggled via the header button - use `l-ui-body--always-show-navigation` to restore the pinned sidebar behaviour
- Renamed Stimulus controller from `l-ui--mobile-navigation` to `l-ui--navigation` as it now has utility on both desktop and mobile
- Renamed `l-ui-button--mobile-navigation` to `l-ui-button--navigation-toggle`

## [0.1.3] - 2026-03-14

### Added

- `l-ui-utility--mt-4` and `l-ui-utility--mt-8` margin-top utilities

### Changed

- Panel closes when navigating to a new page on mobile
- Panel button is now draggable on mobile
- Better Safari support for panel
- Cleaner link styles
- Updated message bubble avatar background
- Updated conversation rounding
- Removed top padding from panel conversations

### Fixed

- Panel scrolling on mobile no longer scrolls the page behind it
- Panel not working on devise based controllers
- Issue with conversation container height

## [0.1.2] - 2026-02-27

### Added

- Conversation component with markdown support, typing indicators, and token fade-in animation
- Scroll-to-bottom button in conversations
- Movable panel toggle button with drag-and-drop repositioning
- Link utility class
- Form field utility class

### Changed

- Improved message styles and spacing
- Better table header and secondary nav styling
- Improved accessibility across components
- Switch track unchecked state uses neutral colour instead of danger
- Extracted shared JavaScript into utility modules (announce, layout, storage)
- Extracted inline SVG icons (close, moon, sun, hamburger, chevron right) into engine assets
- Rebuilt CSS from engine source every 5 seconds in development

### Fixed

- Use `main_app` Devise routes in engine views
- Overflow on code blocks, surfaces, and markdown tables
- Margins on small screens when vertically centred
- Select element styling
- Tabs controller issue
- Odd scrolling behaviour

## [0.1.1] - 2026-02-17

### Added

- Accent color tokens (`--accent`, `--accent-foreground`) for easy brand color customisation - primary buttons, active tabs, and active navigation items all inherit from these two variables
- `layered:ui:create_overrides` generator creates a color overrides file that is preserved across upgrades
- Bundled Manrope and Inter fonts as self-hosted woff2 files, removing the dependency on Google Fonts CDN
- CI workflow with GitHub Actions
- Kamal deployment support for the dummy app

### Changed

- Active navigation items and tabs now use the accent color instead of the foreground color
- Install generator now also creates the overrides file and imports it into `application.css`
- Header icon and logo elements include `w-auto` to prevent layout shift

### Removed

- Google Fonts preconnect links from the application layout

## [0.1.0] - 2026-02-16

Initial release.

- Responsive layout system with header, sidebar navigation, main content area, and resizable panel
- Design tokens as CSS custom properties with light and dark theme support
- Stimulus controllers for theme switching, mobile navigation, panel, modal, and tabs
- Component styles for buttons, forms, switches, surfaces, tables, tabs, notices, badges, conversations, and pagination
- Install generator (`layered:ui:install`) to copy CSS and JS imports into the host app
- Optional Devise and Pagy integrations
- Accessibility work towards WCAG 2.2 AA
