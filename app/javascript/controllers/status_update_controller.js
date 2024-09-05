import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["select", "submitButton"]

  connect() {
    this.resetForm()
  }

  resetForm() {
    this.initialValue = this.selectTarget.value
    this.toggleSubmitButton()
  }

  toggleSubmitButton() {
    const currentValue = this.selectTarget.value
    this.submitButtonTarget.disabled = currentValue === this.initialValue
  }
}