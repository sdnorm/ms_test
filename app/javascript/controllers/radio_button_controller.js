import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="radio-button"
export default class extends Controller {
  // static values = { message: String};
  static targets = ["fieldset"]

  selectFieldset(event) {
    // disable all fieldsets, only enable the current one
    // add to selector classes for 'input like' divs that you want to disable.
    const selectedFieldset = event.params.fieldset
    console.log(selectedFieldset)
    this.fieldsetTargets.forEach( fs => {
      if (fs.id == selectedFieldset) {
        fs.disabled = false
        fs.classList.toggle('hidden')
        fs.querySelector('option:not(:empty)').selected = true
        fs.querySelectorAll('input').forEach(so => {so.disabled = false })
        fs.querySelectorAll('.selected-option', 'div.input-group').forEach(so => {so.classList.remove('disabled') })
      } else {
        fs.disabled = true
        if (!fs.classList.contains('hidden')) { fs.classList.toggle('hidden') }
        fs.querySelector('option:empty').selected = true
        fs.querySelectorAll('input').forEach(so => {so.disabled = true })
        fs.querySelectorAll('input').forEach(so => {so.value = "" })
        fs.querySelectorAll('.selected-option').forEach(so => {so.classList.add('disabled')})
      }
    })
  }

  deselectFieldset(event) {
    // disable all fieldsets, only enable the current one
    // add to selector classes for 'input like' divs that you want to disable.
    const selectedFieldset = event.params.fieldset
    this.fieldsetTargets.forEach( fs => {
      if (fs.id != selectedFieldset) {
        fs.disabled = true
        if (!fs.classList.contains('hidden')) { fs.classList.toggle('hidden') }
        fs.querySelectorAll('input').forEach(so => {so.disabled = true })
        fs.querySelectorAll('input').forEach(so => {so.value = "" })
        fs.querySelectorAll('.selected-option').forEach(so => {so.classList.add('disabled')})
        fs.querySelector('#order_sheet_general_budget_type').value = ""
      }
    })
  }
}
