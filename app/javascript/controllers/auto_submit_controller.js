import { Controller } from "@hotwired/stimulus"

// Фільтри застосовуються автоматично: селекти — одразу, текстові поля — з невеликою затримкою.
export default class extends Controller {
  static values = { delay: { type: Number, default: 300 } }

  connect() {
    this.timer = null
  }

  submit(event) {
    if (event.type === "input") {
      clearTimeout(this.timer)
      this.timer = setTimeout(() => this.element.requestSubmit(), this.delayValue)
      return
    }

    this.element.requestSubmit()
  }

  disconnect() {
    clearTimeout(this.timer)
  }
}
