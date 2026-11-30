import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["image", "modal", "counter", "prevButton", "nextButton"]

  connect() {
    this.photos = []
    this.index = 0
    this.onKeydown = (event) => {
      if (!this.modalTarget.classList.contains("show")) return
      if (event.key === "ArrowLeft") this.previous()
      if (event.key === "ArrowRight") this.next()
    }
    document.addEventListener("keydown", this.onKeydown)
  }

  disconnect() {
    document.removeEventListener("keydown", this.onKeydown)
  }

  open(event) {
    // Мініатюри містять усі фото товару; головне фото відкриває той самий список
    this.photos = Array.from(this.element.querySelectorAll('[data-gallery-target="thumb"]'))
    this.index = Math.max(0, Number(event.currentTarget.dataset.index) || 0)

    const many = this.photos.length > 1
    this.prevButtonTarget.hidden = !many
    this.nextButtonTarget.hidden = !many
    this.counterTarget.hidden = !many

    this.render()
    // Bootstrap підключено через importmap як UMD-бандл: Modal живе в window.bootstrap
    window.bootstrap.Modal.getOrCreateInstance(this.modalTarget).show()
  }

  previous(event) {
    if (event) event.preventDefault()
    if (!this.photos.length) return
    this.index = (this.index - 1 + this.photos.length) % this.photos.length
    this.render()
  }

  next(event) {
    if (event) event.preventDefault()
    if (!this.photos.length) return
    this.index = (this.index + 1) % this.photos.length
    this.render()
  }

  render() {
    const photo = this.photos[this.index]
    if (!photo) return
    this.imageTarget.src = photo.dataset.fullImage || photo.src
    this.imageTarget.alt = photo.alt || ""
    this.counterTarget.textContent = `${this.index + 1} / ${this.photos.length}`
  }
}
