# layered-ui-rails

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![CI](https://github.com/layered-ai-public/layered-ui-rails/actions/workflows/ci.yml/badge.svg)](https://github.com/layered-ai-public/layered-ui-rails/actions/workflows/ci.yml)
[![WCAG 2.2 AA](https://img.shields.io/badge/WCAG_2.2-AA-green)](https://www.w3.org/WAI/WCAG22/quickref/)
[![Website](https://img.shields.io/badge/Website-layered.ai-purple)](https://www.layered.ai/)
[![GitHub](https://img.shields.io/badge/GitHub-layered--ui--rails-black)](https://github.com/layered-ai-public/layered-ui-rails)
[![Discord](https://img.shields.io/badge/Discord-join-5865F2)](https://discord.gg/aCGqz9Bx)
[![YouTube](https://img.shields.io/badge/YouTube-subscribe-FF0000)](https://www.youtube.com/@UseLayeredAi)
[![X](https://img.shields.io/badge/X-follow-000000)](https://x.com/UseLayeredAi)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-follow-0A66C2)](https://www.linkedin.com/company/uselayeredai/)

An open source, Rails 8+ engine that provides WCAG 2.2 AA compliant design tokens, Tailwind CSS utilities, and Stimulus controllers for theme switching, mobile navigation, slide-out panels, modals, and tabs. See the [live demo](https://layered-ui-rails.layered.ai).

<table align="center">
  <tr>
    <td align="center">
      <img src="https://github.com/layered-ai-public/layered-ui-rails/raw/refs/heads/main/test/dummy/app/assets/images/light_desktop.webp" alt="Light theme (desktop)" height="300">
      <img src="https://github.com/layered-ai-public/layered-ui-rails/raw/refs/heads/main/test/dummy/app/assets/images/light_mobile.webp" alt="Light theme (mobile)" height="300">
    </td>
    <td width="20"></td>
    <td align="center">
      <img src="https://github.com/layered-ai-public/layered-ui-rails/raw/refs/heads/main/test/dummy/app/assets/images/dark_desktop.webp" alt="Dark theme (desktop)" height="300">
      <img src="https://github.com/layered-ai-public/layered-ui-rails/raw/refs/heads/main/test/dummy/app/assets/images/dark_mobile.webp" alt="Dark theme (mobile)" height="300">
    </td>
  </tr>
  <tr>
    <td align="center"><em>Light theme (desktop and mobile)</em></td>
    <td></td>
    <td align="center"><em>Dark theme (desktop and mobile)</em></td>
  </tr>
</table>

## Quick start

The fastest way to get going is [layered-foundation-rails](https://github.com/layered-ai-public/layered-foundation-rails) - an accessible Rails starter app with `layered-ui-rails` pre-installed and configured. It also includes additional skills and scripts to get you on your way.

Clone the complete starter app:

```bash
git clone https://github.com/layered-ai-public/layered-foundation-rails.git myapp
cd myapp
bin/rails layered:foundation:setup
```

Or apply it as a Rails template:

```bash
rails new myapp --css tailwind \
  -m https://raw.githubusercontent.com/layered-ai-public/layered-foundation-rails/main/template.rb
```

Adding `layered-ui-rails` to an existing app? See [Installation](#installation).

## Features

- **Dark/light theme** - system preference detection with localStorage persistence and manual toggle
- **Responsive layout** - header, sidebar navigation, main content area, and optional resizable panel
- **WCAG 2.2 AA compliant** - skip links, focus indicators, ARIA attributes, and 4.5:1 contrast ratios
- **Components** - buttons, forms, comboboxes, surfaces, tables, tabs, notices, badges, tags, progress bars, conversations, modals, popovers, and pagination
- **Optional integrations** - Devise authentication and Pagy pagination with styled views
- **Customisable branding** - Override the default logos and icons and colors
- **Google Lighthouse** - `layered-ui-rails` scores a [perfect 100](https://github.com/layered-ai-public/layered-ui-rails/raw/refs/heads/main/test/dummy/app/assets/images/lighthouse.webp) across all four Google Lighthouse categories - performance, accessibility, best practices, and SEO

## Requirements

- Ruby on Rails >= 8.0
- Tailwind CSS Rails >= 4.0
- Importmap Rails >= 2.0
- Stimulus Rails >= 1.0

## Agent skill

An [agent skill](https://agentskills.io) is included so AI coding agents can work with `layered-ui-rails` in your project. Once installed, the agent can handle the full setup - just ask it to add `layered-ui-rails` to your app and it will install the gem, run the generator, and configure your layout.

**Project install** - scoped to a single repo, available to all contributors:

```bash
bin/rails generate layered:ui:install_agent_skill
```

**Global install** - available across all your projects:

```bash
./install-skill.sh
# or install remotely without cloning the repo:
curl -fsSL https://raw.githubusercontent.com/layered-ai-public/layered-ui-rails/main/install-skill.sh | sh
```

## Installation

Add to your Gemfile and install:

```bash
bundle add layered-ui-rails
bin/rails generate layered:ui:install
```

The install generator will:
- Add `@import "../builds/tailwind/layered_ui";` to your `application.css` (the engine's CSS is served straight from the gem via [tailwindcss-rails' engine support](https://github.com/rails/tailwindcss-rails#rails-engines-support-experimental), so it stays in sync when you upgrade)
- Create `app/assets/tailwind/layered_ui_overrides.css` for your theme customisations (never overwritten on re-install)
- Add `import "layered_ui"` to your `application.js`

To let AI coding agents work with `layered-ui-rails` in your project, install the included [agent skill](#agent-skill):

```bash
bin/rails generate layered:ui:install_agent_skill
```

Then update your application layout to render the engine layout. Place any `content_for` blocks and `l_ui_add_body_class` calls **above** the render call - the engine layout reads them when it renders, so they must be defined first:

```erb
<% l_ui_add_body_class "l-ui-body--always-show-navigation" %>

<% content_for :l_ui_navigation_items do %>
  <%= l_ui_navigation_item "Home", root_path %>
<% end %>

<%= render template: "layouts/layered_ui/application" %>
```

## Customising theme tokens

All colors are CSS custom properties on `:root`, customised in layers:

- **Neutral tint:** Set `--l-ui-hue` (0-360) and `--l-ui-chroma` (0 = pure grey, keep at or below 0.06) to tint every neutral, icon and primary button at once. Set them again in `.dark` to give dark mode its own hue.
- **Tier 1 - Accent:** Set `--accent` and `--accent-foreground` for quick branding.
- **Tier 2 - Full palette:** Override any individual token. Includes `--button-primary-bg` and `--button-primary-text` which default to the accent pair but can be overridden independently (e.g. a pink accent that needs white button text in dark mode).

```css
/* app/assets/tailwind/application.css */
@import "../builds/tailwind/layered_ui";

:root {
  --accent: oklch(0.58 0.19 255);
  --accent-foreground: oklch(1 0 0);
}

.dark {
  --accent: oklch(0.72 0.14 255);
  --accent-foreground: oklch(0.2044 0 0);
  --button-primary-text: oklch(1 0 0); /* white icons/text on colored buttons */
}
```

`content_for :l_ui_head` injects arbitrary content into `<head>` (third-party scripts, a page-specific inline `<script>`, meta tags, preload hints). As a rule of thumb, styles are easier to maintain elsewhere: layered-ui token and component overrides fit in the overrides file above, and other custom styling fits in your app's own application stylesheet, like any normal Rails app.

For *dynamic* theming whose values are only known per request (e.g. per-tenant branding), a good option is to serve the tokens as a stylesheet from a Rails controller and link it via `:l_ui_head` - Turbo- and CSP-friendly, and it keeps styling out of the markup:

```erb
<% content_for :l_ui_head do %>
  <%= stylesheet_link_tag tenant_theme_path(current_tenant) %>
<% end %>
```

> **Security:** never interpolate user-supplied strings directly into the served CSS - this allows CSS injection (Important: Validate or sanitise any user-derived values before interpolation).

> **CSP and Turbo:** a stylesheet served from your own origin satisfies a strict `Content-Security-Policy: style-src 'self'` with no nonce, and Turbo caches it by URL - both reasons the linked-stylesheet pattern above is preferable. If you do inject an inline `<style>` block instead, add a nonce with Rails' `content_security_policy_nonce` helper (Rails includes the matching nonce in the CSP header automatically), and note Turbo's preview pass may briefly show stale tokens from a cached snapshot.

See the [Colors documentation](https://layered-ui-rails.layered.ai/layout_colors) for the full list of tokens.

## App name, logo and icons

The header shows your app's name until you add a logo. The name comes from your Rails application module (`JustWearables` becomes "Just Wearables"), and is also the page title when `@page_title` isn't set. To change it:

```ruby
# config/initializers/layered_ui.rb
Layered::Ui.app_name = "Just Wearables Ltd"
```

To use a logo and your own icons, add these files to `app/assets/images/layered_ui/` in your host app. On phones the header swaps the logo for the icon, so add both. Until you add icons, the favicon is a plain dot.

| File | Used for |
|---|---|
| `logo_light.svg` | Header logo (light theme) |
| `logo_dark.svg` | Header logo (dark theme) |
| `icon_light.svg` | Favicon and header icon (light theme) |
| `icon_dark.svg` | Favicon and header icon (dark theme) |
| `apple_touch_icon.png` | Apple touch icon |

For pages with a layout of your own, such as a marketing site, render the same `<head>` contents (title, description, icons, stylesheet, importmap and `:l_ui_head`) with:

```erb
<head>
  <%= render "layouts/layered_ui/head" %>
</head>
```

layered-ui-rails uses two patterns for per-request overrides:

- **Instance variables** (`@l_ui_*`) - used for small changes like URLs. The engine renders the surrounding markup and just swaps the src/href.
- **`content_for`** - used when the full markup needs to change. You supply the complete tag, so you can set classes, attributes, or wrap elements as needed.

For per-request logos (e.g. per-tenant branding), use `content_for` because the `<img>` tag itself carries classes that control layout and theme switching:

```erb
<% content_for :l_ui_logo_light do %>
  <%= image_tag @tenant.logo_light_url, alt: "", class: "l-ui-header__logo l-ui-header__logo--light" %>
<% end %>

<% content_for :l_ui_logo_dark do %>
  <%= image_tag @tenant.logo_dark_url, alt: "", class: "l-ui-header__logo l-ui-header__logo--dark" %>
<% end %>
```

To adjust the size of the logo or header icon, override `.l-ui-header__logo` or `.l-ui-header__icon` in `layered_ui_overrides.css` (created by `bin/rails generate layered:ui:create_overrides`). Commented examples are included in the Tier 3 section of that file.

For per-request icons, set instance variables - the engine renders `<link>` and `<img>` tags that only need a URL to vary:

```ruby
@l_ui_icon_light_url = @tenant.icon_light_url
@l_ui_icon_dark_url = @tenant.icon_dark_url
@l_ui_apple_touch_icon_url = @tenant.apple_touch_icon_url
@l_ui_panel_icon_light_url = @tenant.panel_icon_light_url
@l_ui_panel_icon_dark_url = @tenant.panel_icon_dark_url
```

> **Security:** Rails HTML-escapes URL values, so XSS via attribute injection is mitigated. However, if values are tenant-controlled, validate that they are legitimate URLs - reject `javascript:` schemes and ensure values point to expected origins.

## Authentication

The engine reads the signed-in user through `l_ui_current_user`, which delegates to your app's `current_user` helper by default. If your app uses a different helper (e.g. a Devise `Member` model, or Rails' built-in authentication generator with a custom name), configure it in an initializer:

```ruby
# config/initializers/layered_ui.rb
Layered::Ui.current_user_method = :current_member
```

If your Devise mapping isn't `:user` (e.g. `devise_for :members`), also set the scope so the header and sidebar link to the right registration, session, and logout paths:

```ruby
# config/initializers/layered_ui.rb
Layered::Ui.devise_scope = :member
```

Apps without authentication need no configuration - the user section of the navigation simply doesn't render. The sidebar shows the user's `name` and `email` when the model responds to those methods. Only one method is supported, so apps with multiple Devise scopes should pick the one to display.

## Documentation

An online version of the documentation is available at **[layered-ui-rails.layered.ai](https://layered-ui-rails.layered.ai)**.

You can also run the included dummy app locally for development and testing:

```bash
git clone https://github.com/layered-ai-public/layered-ui-rails.git
cd layered-ui-rails
bundle install
cd test/dummy && bin/rails db:setup && bin/dev
```

The dummy app serves as both a living style guide and a test harness, with interactive examples and code snippets for every component.

### Deploying the dummy app

The dummy app can be deployed with [Kamal](https://kamal-deploy.org). Set the required environment variables and deploy from `test/dummy`:

```bash
cd test/dummy
export KAMAL_DEPLOY_IP=<server-ip>
export KAMAL_DEPLOY_DOMAIN=<domain>
export KAMAL_SSH_KEY=<path-to-ssh-key> # optional; omit when the key is served by an SSH agent
kamal deploy
```

## Accessibility audits

The latest accessibility audits are available at **[https://github.com/layered-ai-public/layered-ui-rails/blob/main/audits/accessibility](https://github.com/layered-ai-public/layered-ui-rails/blob/main/audits/accessibility)**.

## Contributing

This project is still in its early days. We welcome issues, feedback, and ideas - they genuinely help shape the direction of the project. That said, we're holding off on accepting pull requests for now to stay focused on getting the foundations right. Thank you for your patience and interest. See [CLA.md](CLA.md) for the full policy.

## License

Released under the [Apache 2.0 License](LICENSE).

Copyright 2026 LAYERED AI LIMITED (UK company number: 17056830). See [NOTICE](NOTICE) for attribution details.

## Trademarks

The source code is fully open, but the layered.ai name, logo, and brand assets are trademarks of LAYERED AI LIMITED. The Apache 2.0 license does not grant rights to use the layered.ai branding. Forks and redistributions must use a distinct name. See [TRADEMARK.md](TRADEMARK.md) for the full policy.
