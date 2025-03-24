import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["editForm", "currentValue"]
  
  connect() {
    // Close the dropdown when clicking outside
    this.clickOutsideHandler = this.clickOutside.bind(this)
    document.addEventListener('click', this.clickOutsideHandler)
    
    // Listen for progress update result events
    this.updateResultHandler = this.handleUpdateResult.bind(this)
    document.addEventListener('progress-update-result', this.updateResultHandler)
    
    // Get the order sheet ID from the toggle button
    const toggleButton = this.element.querySelector('[data-action*="inline-progress#toggleEdit"]');
    if (toggleButton) {
      this.orderSheetId = toggleButton.dataset.orderSheetId;
    }
  }
  
  disconnect() {
    document.removeEventListener('click', this.clickOutsideHandler)
    document.removeEventListener('progress-update-result', this.updateResultHandler)
  }
  
  toggleEdit(event) {
    event.preventDefault()
    event.stopPropagation()
    
    if (this.editFormTarget.classList.contains('hidden')) {
      this.showEditForm()
    } else {
      this.hideEditForm()
    }
  }
  
  showEditForm() {
    this.editFormTarget.classList.remove('hidden')
  }
  
  hideEditForm() {
    this.editFormTarget.classList.add('hidden')
  }
  
  cancel(event) {
    if (event) event.preventDefault()
    this.hideEditForm()
  }
  
  submitEnd(event) {
    // We'll let the handleUpdateResult method decide whether to close the form
    // Note: Don't close the form here as it may cause the form to disappear before Turbo finishes
  }
  
  handleUpdateResult(event) {
    if (!event.detail || event.detail.orderSheetId != this.orderSheetId) {
      return;
    }
    
    if (event.detail.success) {
      this.hideEditForm()
    }
  }
  
  clickOutside(event) {
    // If the form is open and the click is outside the component, close it
    if (!this.element.contains(event.target) && 
        !this.editFormTarget.classList.contains('hidden')) {
      this.hideEditForm()
    }
  }
} 