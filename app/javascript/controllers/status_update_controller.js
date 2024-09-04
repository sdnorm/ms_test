import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form"]

  update(event) {
    event.preventDefault()
    this.formTarget.requestSubmit()
  }
}