import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]

  connect() {
    this.inputTarget.addEventListener("blur", this.convertToDecimal)
  }

  disconnect() {
    this.inputTarget.removeEventListener("blur", this.convertToDecimal)
  }

  convertToDecimal = () => {
    const inputValue = parseFloat(this.inputTarget.value)
    if (!isNaN(inputValue)) {
      this.inputTarget.value = inputValue.toFixed(2)
    }
  }
}
