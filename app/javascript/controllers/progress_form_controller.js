import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["statusMessage", "spinner", "submitButton"]

  connect() {
    // Listen for progress update result events
    this.updateResultHandler = this.handleUpdateResult.bind(this)
    document.addEventListener('progress-update-result', this.updateResultHandler)
    
    // Get the order sheet ID from the form action
    if (this.element && this.element.action) {
      const orderSheetIdMatch = this.element.action.match(/order_sheets\/(\d+)\/update_progress/);
      this.orderSheetId = orderSheetIdMatch ? orderSheetIdMatch[1] : null;
    }
  }

  disconnect() {
    document.removeEventListener('progress-update-result', this.updateResultHandler)
    if (this.fadeOutTimer) {
      clearTimeout(this.fadeOutTimer)
    }
  }

  submitting() {
    this.showSpinner()
    this.updateStatus("Updating...", "text-blue-500")
  }

  submitted() {
    this.hideSpinner()
  }
  
  handleUpdateResult(event) {
    // Only process events for this specific form
    if (!event.detail || event.detail.orderSheetId != this.orderSheetId) {
      return;
    }
    
    // Update status based on success
    if (event.detail.success) {
      this.updateStatus("Updated!", "text-green-500")
      
      // Set a timer to fade out the success message after 3 seconds
      if (this.fadeOutTimer) {
        clearTimeout(this.fadeOutTimer)
      }
      
      this.fadeOutTimer = setTimeout(() => {
        this.fadeOutMessage()
      }, 3000)
    } else {
      const message = event.detail.message || "Failed to update"
      this.updateStatus(message, "text-red-500")
    }
  }
  
  fadeOutMessage() {
    if (this.hasStatusMessageTarget) {
      // Add a transition class for smooth fading
      this.statusMessageTarget.classList.add('transition-opacity', 'duration-1000')
      this.statusMessageTarget.style.opacity = '0'
      
      // Clear the message after the transition completes
      setTimeout(() => {
        this.statusMessageTarget.textContent = ''
        this.statusMessageTarget.style.opacity = '1'
        this.statusMessageTarget.classList.remove('transition-opacity', 'duration-1000')
      }, 1000)
    }
  }
  
  updateStatus(message, className) {
    if (this.hasStatusMessageTarget) {
      this.statusMessageTarget.textContent = message
      
      // Update the status class
      this.statusMessageTarget.className = "text-xs " + className
      
      // Reset opacity in case it was faded
      this.statusMessageTarget.style.opacity = '1'
    }
  }
  
  showSpinner() {
    if (this.hasSpinnerTarget) {
      this.spinnerTarget.classList.remove('hidden')
    }
    
    if (this.hasSubmitButtonTarget) {
      this.submitButtonTarget.disabled = true
    }
  }
  
  hideSpinner() {
    if (this.hasSpinnerTarget) {
      this.spinnerTarget.classList.add('hidden')
    }
    
    if (this.hasSubmitButtonTarget) {
      this.submitButtonTarget.disabled = false
    }
  }
} 