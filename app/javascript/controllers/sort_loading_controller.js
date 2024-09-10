import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  showLoading(event) {
    const loadingIndicator = document.getElementById('sort-loading-indicator')
    loadingIndicator.classList.remove('hidden')

    // Hide the loading indicator after the page has finished loading
    document.addEventListener('turbo:load', () => {
      loadingIndicator.classList.add('hidden')
    }, { once: true })
  }
}