import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["image", "modal"]

  open(event) {
    const source = event.currentTarget
    this.imageTarget.src = source.dataset.fullImage || source.src
    this.imageTarget.alt = source.alt || ""

    // Bootstrap підключено через importmap як UMD-бандл, тому Modal живе
    // у window.bootstrap, а не в імпортованому ESM-просторі імен.
    window.bootstrap.Modal.getOrCreateInstance(this.modalTarget).show()
  }
}
