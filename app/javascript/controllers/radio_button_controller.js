import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="radio-button"
export default class extends Controller {
  // static values = { message: String};
  static targets = ["fieldset"]

  connect() {
    // Enable the fieldset that matches the currently selected radio button
    const selectedRadio = document.querySelector('input[name="order_sheet[budget_type]"]:checked')
    if (selectedRadio) {
      this.enableMatchingFieldset(selectedRadio.value)
    }
  }

  selectFieldset(event) {
    this.enableMatchingFieldset(event.target.value)
  }

  deselectFieldset() {
    // Disable all fieldsets when AVOD is selected
    this.fieldsetTargets.forEach(fieldset => {
      fieldset.disabled = true
      fieldset.classList.add("hidden")
    })
  }

  enableMatchingFieldset(value) {
    this.fieldsetTargets.forEach(fieldset => {
      const shouldEnable = fieldset.id === `${value}_budget_types`
      fieldset.disabled = !shouldEnable
      fieldset.classList.toggle("hidden", !shouldEnable)
    })
  }
}
