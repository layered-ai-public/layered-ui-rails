# Upgrading

## 0.31.0

### The layered.ai logo and icons are no longer the defaults

The header now shows your app's name, taken from your Rails application module, until you add a logo. The favicon and touch icon are a plain dot. `layered_ui/logo_light.svg` and `layered_ui/logo_dark.svg` no longer ship with the gem, so an `image_tag` that points at them raises `Propshaft::MissingAssetError`.

- If your app already has its own files in `app/assets/images/layered_ui/`, nothing changes.
- If your app has logo files there but no icons, add `icon_light.svg` and `icon_dark.svg` too, as phones show the icon in place of the logo.
- If your app is a layered.ai one, copy the five files from this repository's `test/dummy/app/assets/images/layered_ui/` (`logo_light.svg`, `logo_dark.svg`, `icon_light.svg`, `icon_dark.svg`, `apple_touch_icon.png`) into its own `app/assets/images/layered_ui/`.

### Icons that follow the neutral tint

If you set `--l-ui-chroma`, an `image_tag` with the `l-ui-icon` class stays black or white. Use `l_ui_icon` to have it follow the tint:

```erb
<%# Before %>
<%= image_tag "layered_ui/icon_home.svg", alt: "", class: "l-ui-icon l-ui-icon--sm" %>

<%# After %>
<%= l_ui_icon "home" %>
```

### SVG icons in the navigation are drawn in one colour

A local SVG passed to `l_ui_navigation_item` or `l_ui_navigation_section` through `icon:` or `icon_path:` now takes the theme's foreground colour, and only its shape is used. For one that should keep its own colours, pass the image yourself:

```erb
<%= l_ui_navigation_item "Acme", acme_path, icon_html: image_tag("acme.svg", alt: "", class: "l-ui-navigation__item-icon") %>
```

The shape is set in an inline style. If your Content Security Policy blocks those, icons you've added yourself won't show until you allow `style-src-attr 'unsafe-inline'`. The gem's own icons aren't affected.

If your assets are served from another host, such as a CDN, it must send an `Access-Control-Allow-Origin` header, as it already must for the gem's fonts. Browsers need it to use an image as a shape, so without it `l_ui_icon` icons don't show.

### Every page has a `<title>`

The layout now uses the app's name when `@page_title` isn't set. If you set a title by adding a `<title>` tag to `:l_ui_head`, set `@page_title` instead, as browsers use the first title they find.

## 0.30.0

### Surfaces are bordered rather than filled by default

`.l-ui-surface` now draws a border instead of a background. Previously it drew the subtle `bg-surface` background; that is now opt-in via the new `l-ui-surface--filled` modifier, which swaps the border for the background. This applies to every surface, including `pre.l-ui-surface` code blocks and `l-ui-surface--collapsible`.

To keep the previous look, add `l-ui-surface--filled` to any surface that should show the background:

```html
<!-- Before: bare surface drew a background; it now draws a border -->
<div class="l-ui-surface">...</div>

<!-- After: opt in to the background -->
<div class="l-ui-surface l-ui-surface--filled">...</div>
```

`l-ui-surface--highlighted` is unchanged - it sets its own background, carries no visible border, and does not need `--filled`.

### `l-ui-surface--collapsible-highlighted` is removed

Collapsible surfaces now take the same background modifiers as any other surface, so the combined modifier is gone. Replace it with `--collapsible` plus `--highlighted`:

| Old class                               | New classes                                             |
| --------------------------------------- | ------------------------------------------------------- |
| `l-ui-surface--collapsible-highlighted` | `l-ui-surface--collapsible l-ui-surface--highlighted`   |

A bare `l-ui-surface--collapsible` follows the new default too: bordered, no background. Add `l-ui-surface--filled` to keep its previous look.

## 0.27.0

### The search box can search as you type

`l_ui_search_form` can now submit as the field changes, with its clear button inside the field rather than beside it. It is opt-in: pass `live: true`, along with the `turbo_frame:` the response lands in.

```erb
<%= l_ui_search_form(@q, url: users_path, fields: [:name], turbo_frame: "users",
                     live: true, count: @pagy.count, page_param: "users_page") %>
```

Existing call sites keep submitting when asked to, so nothing breaks by standing still. A frame on its own does not turn typing on - where a response renders and whether typing should submit are separate decisions - and `live: true` without a `turbo_frame:` raises.

Two defaults changed, so check any call site that relied on them:

- `button:` no longer renders a visible **Search** button *in live mode*. The submit is still there, just neither seen nor tabbed to, so Enter and a JavaScript-less browser still work. Pass `button: "Search"` to bring the visible button back. A form that is not live still gets a visible one.
- `clear:` now means the in-field clear button, on by default whenever `turbo_frame:` is given.

The separate outline clear button is gone, and so is the "requires an explicit `url:` when `clear:` is set" error. Clearing means clearing the field and submitting, which the `l-ui--search-form` controller does - and that goes on any form given a `turbo_frame:`, to preserve the other scopes - so a form that submits when asked to clears from inside the field too. Only an unframed form has no controller and so no clear button; asking for `clear:` without a frame raises. If you want a clear beside such a form, build the link yourself and wire it to the controller's `clear` action, which rewrites the href so another collection's params survive:

```erb
<%= link_to "Clear", users_path, class: "l-ui-button l-ui-button--outline",
      data: { turbo_frame: "users_collection", turbo_action: "advance",
              action: "click->l-ui--search-form#clear" } %>
```

### Live-only options now raise

`count:` and `min_chars:` describe typing, so they mean nothing to a form that submits when asked to. Passing one to a form that is not live used to be dropped in silence, leaving a form that looked configured and was not; it now raises and names itself. `clear:` is not one of these - it follows the controller rather than live mode, so it is fine on a framed form either way.

### Have results announced

With no button to press, a screen reader is told nothing when results change. Pass the size of the result set so it is announced:

```erb
<%= l_ui_search_form(@q, url: users_path, fields: [:name], turbo_frame: "users",
                     live: true, count: @pagy.count) %>
```

Without `count:` nothing is announced, and `live: true` with no `count:` now logs a warning in development.

### Name each collection's page param

When two scoped collections share a page, a search preserves the other's params and resets its own page. Which param is its own used to be guessed from the Ransack `search_key` - `users_q` meant `users_page` - but Pagy's `page_key:` is yours to choose and need not follow that shape. Name it instead, on both the form and the frame carrying `rewriteLink`:

```erb
<%= turbo_frame_tag "users_collection", data: { turbo_action: "advance",
      controller: "l-ui--search-form", l_ui__search_form_scope_value: "users_q",
      l_ui__search_form_page_param_value: "users_page",
      action: "click->l-ui--search-form#rewriteLink" } do %>
  <%= l_ui_search_form(@users_q, url: users_path, fields: [:name],
                       page_param: "users_page", turbo_frame: "users_collection") %>
<% end %>
```

It defaults to `"page"`, which is right for a single unscoped collection. If your `page_key:` happened to match the old guess, naming it changes nothing; if it did not, this fixes a page param that was leaking into every preserved submit.

### `l_ui_search_control` defaults to non-live

The standalone control is for hand-built forms, which are exactly the forms that may not carry the `l-ui--search-form` controller, so `live:` is now off there too. Pass `live: true` where you want the typing behaviour. Its `clear:` follows `live:`, since `live: true` vouches for the controller being there; pass `clear: true` for a form that carries the controller but should not submit as you type.

## 0.26.0

### Danger button labels take their colour from `--danger-foreground`

`.l-ui-button--danger` no longer hard-codes a white label; it uses the new `--danger-foreground` token, which is white in light mode and near-black in dark mode so the label keeps its 4.5:1 contrast against the default `--danger`.

Nothing to do unless you override `--danger` yourself. If your dark-mode danger colour is dark enough to need a white label, set the matching foreground alongside it:

```css
.dark {
  --danger: oklch(0.45 0.18 27);
  --danger-foreground: oklch(1 0 0);
}
```

## 0.24.0

### Logout has moved into the sidebar account menu

The signed-in user's name and email in the sidebar are now a menu button. Logout lives inside that menu alongside Settings, so the standalone `l-ui-button--outline-danger` logout button is gone. Nothing to do unless you targeted that button in your own CSS or in a system test - look inside `l-ui-navigation__user-popover` instead.

### Permit `name` for account updates

If your user model has a `name` attribute and you want the new Settings screen to save it, permit it for `:account_update` as well as `:sign_up`:

```ruby
def configure_permitted_parameters
  devise_parameter_sanitizer.permit(:sign_up, keys: [:name])
  devise_parameter_sanitizer.permit(:account_update, keys: [:name])
end
```

### Views generated into your application now win over the engine's

Application views resolve before engine views again, which is what lets you eject any engine view by copying it to the matching path. If you previously ran `bin/rails generate devise:views` and were still seeing the engine's styled views, your generated copies now take over - Devise generates *every* view, so delete the ones you did not mean to change and keep only the individual views you are customising.

## 0.19.0

### Headings no longer carry a divider by default

Headings (`h1`-`h4`) now set type scale and weight only. Previously `h2` rendered a bottom border (`border-b`); that divider is now opt-in via the new `l-ui-heading--section` modifier, so a heading level can be chosen for document structure alone (e.g. an `h2` inside a panel header or hero) without an unwanted rule.

To keep the previous look, add `l-ui-heading--section` to any heading that should show a section divider:

```html
<!-- Before: bare h2 drew a divider -->
<h2>Section title</h2>

<!-- After: opt in to the divider -->
<h2 class="l-ui-heading--section">Section title</h2>
```

### Regenerating the overrides file (optional)

0.19.0 adds commented-out `--l-ui-hero-image` and decorative tint (`--l-ui-tint-*`) token blocks to the overrides scaffold. The defaults ship in the engine, so existing apps need no change. If you want the new commented examples in your own `layered_ui_overrides.css`, regenerate it with the new `--force` flag (this overwrites the file, so copy any customisations out first):

```sh
bin/rails generate layered:ui:create_overrides --force
```

## 0.18.0

### Renamed classes

| Old class                       | New class            | Notes                                                                       |
| ------------------------------- | -------------------- | --------------------------------------------------------------------------- |
| `l-ui-page__width-constrained`  | `l-ui-page__narrow`  | A narrow ~384px column for any compact, centred content, not a page container. |

Search-and-replace `l-ui-page__width-constrained` with `l-ui-page__narrow` in your views.

## 0.14.0 - Strict BEM across all components

This release tightens BEM project-wide: every component modifier is now a true modifier and no longer carries its base styles. Update host app markup so the base class is always present alongside the modifier.

### Search-and-replace in your views/helpers

Wherever a modifier appears without its base, prepend the base class:

| Modifier (used alone)                  | Replace with                                                  |
| -------------------------------------- | ------------------------------------------------------------- |
| `l-ui-button--primary`                 | `l-ui-button l-ui-button--primary`                            |
| `l-ui-button--outline`                 | `l-ui-button l-ui-button--outline`                            |
| `l-ui-button--danger`                  | `l-ui-button l-ui-button--danger`                             |
| `l-ui-button--outline-danger`          | `l-ui-button l-ui-button--outline-danger`                     |
| `l-ui-button--small` (with any colour) | `l-ui-button l-ui-button--<colour> l-ui-button--small`        |
| `l-ui-button--full` (with any colour)  | `l-ui-button l-ui-button--<colour> l-ui-button--full`         |
| `l-ui-button--icon`                    | `l-ui-button l-ui-button--icon`                               |
| `l-ui-button--navigation-toggle`       | `l-ui-button l-ui-button--navigation-toggle`                  |
| `l-ui-surface--highlighted`            | `l-ui-surface l-ui-surface--highlighted`                      |
| `l-ui-surface--collapsible`            | `l-ui-surface l-ui-surface--collapsible`                      |
| `l-ui-surface--collapsible-highlighted`| `l-ui-surface l-ui-surface--collapsible-highlighted`          |
| `l-ui-tabs__tab--active`               | `l-ui-tabs__tab l-ui-tabs__tab--active`                       |
| `l-ui-navigation__item--active`        | `l-ui-navigation__item l-ui-navigation__item--active`         |
| `l-ui-table__cell--primary`            | `l-ui-table__cell l-ui-table__cell--primary`                  |
| `l-ui-table__cell--action`             | `l-ui-table__cell l-ui-table__cell--action`                   |
| `l-ui-table__header-cell--action`      | `l-ui-table__header-cell l-ui-table__header-cell--action`     |
| `l-ui-form__group--large-gap`          | `l-ui-form__group l-ui-form__group--large-gap`                |
| `l-ui-message--sent`                   | `l-ui-message l-ui-message--sent`                             |
| `l-ui-page--with-navigation`           | `l-ui-page l-ui-page--with-navigation`                        |

### Renamed classes

A few classes that read as modifiers were not deltas of their named base; they have been renamed to reflect their actual role:

| Old class                          | New class                          | Notes                                                                  |
| ---------------------------------- | ---------------------------------- | ---------------------------------------------------------------------- |
| `l-ui-page--vertically-centered`   | `l-ui-page__vertically-centered`   | Used as a child of `l-ui-page` (the layout already provides the page). |
| `l-ui-page--width-constrained`     | `l-ui-page__width-constrained`     | Same - it's an inner wrapper, not a page modifier.                     |
| `l-ui-label--checkbox`             | `l-ui-checkbox-container__label`   | Belongs to `l-ui-checkbox-container`, not the standalone `l-ui-label`. |
| `l-ui-stream-fade-word`            | `l-ui-stream-fade__word`           | A child of `l-ui-stream-fade`, written BEM-correct as an element.      |
| `l-ui-select-wrapper`              | `l-ui-select-container`            | Renamed for consistency with other `*-container` wrapper classes.      |
| `l-ui-button--panel-close`         | `l-ui-panel__close-button`         | Panel-specific positioning belongs to the panel block, not the button. |

### Table action element

`l-ui-table__action` is now a real element and is required on every action link/button inside an `l-ui-table__cell--action`. The previous descendant selector that styled bare `<a>`/`<button>` has been removed, so unmarked elements will render unstyled. Combine with `--danger` for destructive actions:

```html
<td class="l-ui-table__cell l-ui-table__cell--action">
  <a class="l-ui-table__action" href="/edit">Edit</a>
  <button class="l-ui-table__action l-ui-table__action--danger">Delete</button>
</td>
```

### Checkbox input class

`l-ui-checkbox` is now a real class. Previously, checkbox inputs inside `.l-ui-checkbox-container` were styled by a descendant selector; that selector has been replaced with an explicit class so the input has a documented hook. Add `l-ui-checkbox` to bare `<input type="checkbox">` elements (or pass `class: "l-ui-checkbox"` to `f.check_box`):

```html
<div class="l-ui-checkbox-container">
  <input class="l-ui-checkbox" type="checkbox" id="opt" value="1">
  <label class="l-ui-checkbox-container__label" for="opt">Option</label>
</div>
```

### Tabs wrapper class

`l-ui-tabs` is now a defined block. Add it to the tabs container so the BEM children (`__list`, `__tab`, `__panel`) have a parent block:

```html
<div class="l-ui-tabs" data-controller="l-ui--tabs">
  <div class="l-ui-tabs__list" role="tablist">...</div>
</div>
```

### State classes pulled into the namespace

Runtime state classes that were toggled as unprefixed `.open` / `.hidden` are now BEM modifiers, so they no longer collide with host-app or Tailwind utility classes of the same name. Stimulus controllers in the engine have been updated; only host apps that observe these classes via custom JS or CSS need to update:

| Old selector                       | New selector                       |
| ---------------------------------- | ---------------------------------- |
| `.l-ui-navigation-container.open`  | `.l-ui-navigation-container--open` |
| `.l-ui-backdrop.open`              | `.l-ui-backdrop--open`             |
| `.l-ui-panel-container.open`       | `.l-ui-panel-container--open`      |
| `.l-ui-panel__button.hidden`       | `.l-ui-panel__button--hidden`      |

`l-ui-page--with-navigation` no longer re-applies `l-ui-page`. The engine layout already pairs the two classes (`class="l-ui-page l-ui-page--with-navigation"`), so most apps need no change; only standalone usages need the base class added.

If you call `l_ui_table` (or `l_ui_sort_link` indirectly), the helper handles its own classes - no changes needed in your view.

### Quick grep to find offenders in a host app

```bash
grep -rEn 'class[:=][^>]*l-ui-(button|surface|tabs__tab|navigation__item|table__cell|table__header-cell|page|form__group|message)--[a-z-]+' \
  app/ --include='*.erb' --include='*.html' --include='*.rb' \
  | grep -vE 'l-ui-(button|surface|tabs__tab|navigation__item|table__cell|table__header-cell|page|form__group|message)\b[^"'\'']*l-ui-\1--'
```

### Visual check after upgrading

If anything looks unstyled, you missed a base class:

- Buttons with only a colour or icon modifier will lose their padding, height, focus ring, and click affordance
- Surfaces will lose padding and rounding
- The active tab will lose its tab styling
- The active nav item will lose its layout
- Primary/action table cells will lose padding and typography
- Action header cells will lose padding and bold heading styles

### Why the change

Modifiers previously re-applied the base utility via `@apply`, so they worked standalone - that drifts from BEM and made the rule for "what's required" inconsistent across components. This release aligns every component with the badge fix from 0.13.x: one base class, modifiers add deltas only.
