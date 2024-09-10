import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog", "progress"]

  connect() {
    // console.log("Modal controller connected")
  }

  open(event) {
    event.preventDefault()
    // console.log("Opening modal")
    this.dialogTarget.showModal()
  }

  open_progress(event) {
    event.preventDefault()
    console.log("Opening modal for progress")
    this.progressTarget.showModal()
  }

  close() {
    // console.log("Closing modal") 
    this.dialogTarget.close()
  }

  close_progress() {
    // console.log("Closing modal for progress")
    this.progressTarget.close()
  }

  closeAfterSubmit(event) {
    if (event.detail.success) {
      this.close()
    }
  }
}