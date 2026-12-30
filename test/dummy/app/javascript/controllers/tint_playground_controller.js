import { Controller } from "@hotwired/stimulus"

// Held at module level so the tint survives Turbo navigations and can be
// tried against the other documentation pages. A full reload clears it.
const sheet = new CSSStyleSheet()
document.adoptedStyleSheets = [...document.adoptedStyleSheets, sheet]

const defaults = { lightHue: 0, lightChroma: 0, darkHue: 0, darkChroma: 0 }
let values = { ...defaults }

export default class extends Controller {
  static targets = ["input", "output", "code"]

  connect() {
    this.render()
  }

  update(event) {
    values[event.target.name] = Number(event.target.value)
    this.render()
  }

  reset() {
    values = { ...defaults }
    this.render()
  }

  render() {
    const css = [
      ":root {",
      `  --l-ui-hue: ${values.lightHue};`,
      `  --l-ui-chroma: ${values.lightChroma};`,
      "}",
      "",
      ".dark {",
      `  --l-ui-hue: ${values.darkHue};`,
      `  --l-ui-chroma: ${values.darkChroma};`,
      "}"
    ].join("\n")

    sheet.replaceSync(css)
    this.codeTarget.textContent = `/* layered_ui_overrides.css */\n\n${css}`
    this.inputTargets.forEach((input) => { input.value = values[input.name] })
    this.outputTargets.forEach((output) => { output.value = values[output.dataset.name] })
  }
}
