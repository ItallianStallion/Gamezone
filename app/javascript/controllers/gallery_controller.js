import { Controller } from "@hotwired/stimulus"

// Головне фото + мініатюри: клік по мініатюрі змінює головне зображення.
export default class extends Controller {
  static targets = ["main", "thumb"]

  select(event) {
    const thumb = event.currentTarget
    this.mainTarget.src = thumb.dataset.fullImage || thumb.src
    this.mainTarget.alt = thumb.alt || ""
    this.mainTarget.dataset.index = thumb.dataset.index

    this.thumbTargets.forEach((item) => item.classList.toggle("active", item === thumb))
  }
}
