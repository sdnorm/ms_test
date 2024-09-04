import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.dismissAfter = this.element.dataset.alertDismissAfterValue
    if (this.dismissAfter) {
      this.timeout = setTimeout(() => {
        this.close()
      }, parseInt(this.dismissAfter))
    }
  }

  close() {
    this.element.remove()
  }

  disconnect() {
    if (this.timeout) {
      clearTimeout(this.timeout)
    }
  }
}