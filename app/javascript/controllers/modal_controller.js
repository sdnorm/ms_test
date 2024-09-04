import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog"]

  connect() {
    console.log("Modal controller connected")
  }

  open(event) {
    event.preventDefault()
    console.log("Opening modal")
    this.dialogTarget.showModal()
  }

  close() {
    console.log("Closing modal")
    this.dialogTarget.close()
  }

  closeAfterSubmit(event) {
    if (event.detail.success) {
      this.close()
    }
  }
}