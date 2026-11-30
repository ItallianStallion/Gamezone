import { Controller } from "@hotwired/stimulus"
import * as bootstrap from "bootstrap"

export default class extends Controller {
  static targets = ["image", "modal"]

  open(event) {
    const source = event.currentTarget
    this.imageTarget.src = source.dataset.fullImage || source.src
    this.imageTarget.alt = source.alt || ""
    bootstrap.Modal.getOrCreateInstance(this.modalTarget).show()
  }
}
