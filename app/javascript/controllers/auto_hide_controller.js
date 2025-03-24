import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    delay: { type: Number, default: 3000 }
  }

  connect() {
    this.timeout = setTimeout(() => {
      this.hide()
    }, this.delayValue)
  }

  disconnect() {
    if (this.timeout) {
      clearTimeout(this.timeout)
    }
  }

  hide() {
    this.element.classList.remove("opacity-100")
    this.element.classList.add("opacity-0")
    
    // Remove element after transition completes
    setTimeout(() => {
      this.element.remove()
    }, 1000)
  }
} 