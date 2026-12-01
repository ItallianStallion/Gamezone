import { Controller } from "@hotwired/stimulus"

// Оновлює лічильник товарів у мобільній панелі фільтрів після Turbo Frame
export default class extends Controller {
  static targets = ["count"]

  connect() {
    this.onFrameLoad = () => this.updateCount()
    document.addEventListener("turbo:frame-load", this.onFrameLoad)
    this.updateCount()
  }

  disconnect() {
    document.removeEventListener("turbo:frame-load", this.onFrameLoad)
  }

  updateCount() {
    const frame = document.getElementById("products_results")
    const count = frame?.querySelector("[data-results-count]")?.textContent.trim()
    if (!count) return

    this.countTargets.forEach((element) => { element.textContent = count })
  }
}
