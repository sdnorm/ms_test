import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static targets = ["form"]

  connect() {
    // No need for special dropdown handling
  }

  search() {
    Rails.fire(this.formTarget, "submit")
  }

  showFlashMessage(message) {
    const flashDiv = document.getElementById('flash');
    if (flashDiv) {
      flashDiv.innerHTML = `
        <div class="fixed top-0 left-0 right-0 z-50">
          <div class="pointer-events-auto mx-auto mb-4 w-96 max-w-full rounded-lg bg-red-100 px-6 py-5 text-sm text-red-700" role="alert">
            <div class="flex items-center justify-between gap-4">
              <div class="flex items-center gap-4">
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="h-5 w-5">
                  <path fill-rule="evenodd" d="M9.401 3.003c1.155-2 4.043-2 5.197 0l7.355 12.748c1.154 2-.29 4.5-2.599 4.5H4.645c-2.309 0-3.752-2.5-2.598-4.5L9.4 3.003zM12 8.25a.75.75 0 01.75.75v3.75a.75.75 0 01-1.5 0V9a.75.75 0 01.75-.75zm0 8.25a.75.75 0 100-1.5.75.75 0 000 1.5z" clip-rule="evenodd"></path>
                </svg>
                <p>${message}</p>
              </div>
              <button onclick="this.closest('div.fixed').remove()" class="inline-flex h-4 w-4 flex-shrink-0 items-center justify-center text-red-400 hover:text-red-600">
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="currentColor" class="h-4 w-4">
                  <path d="M6.28 5.22a.75.75 0 00-1.06 1.06L8.94 10l-3.72 3.72a.75.75 0 101.06 1.06L10 11.06l3.72 3.72a.75.75 0 101.06-1.06L11.06 10l3.72-3.72a.75.75 0 00-1.06-1.06L10 8.94 6.28 5.22z"></path>
                </svg>
              </button>
            </div>
          </div>
        </div>
      `;
      
      // Auto-hide after 5 seconds if not manually closed
      setTimeout(() => {
        const alert = flashDiv.querySelector('.fixed');
        if (alert) {
          alert.remove();
        }
      }, 5000);
    }
  }

  async downloadPdf(event) {
    event.preventDefault();
    const url = event.currentTarget.href;
    
    // If it's a dashboard PDF, open it directly without checking for selected sheets
    if (url.includes('dashboard_pdf')) {
      window.open(url, '_blank');
      return;
    }
    
    try {
      const response = await fetch('/order_sheets/check_selected', {
        method: 'GET',
        headers: {
          'Accept': 'application/json',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
        }
      });
      
      if (response.ok) {
        const data = await response.json();
        
        if (data.has_selected) {
          // Open in new tab when sheets are selected
          window.open(url, '_blank');
        } else {
          // Show flash message without page reload
          this.showFlashMessage('Please select at least one order sheet to generate a PDF.');
        }
      }
    } catch (error) {
      console.error("Error checking selected sheets:", error);
      this.showFlashMessage('An error occurred while checking selected sheets.');
    }
  }

  async downloadCsv(event) {
    event.preventDefault();
    const url = event.currentTarget.href;
    
    try {
      const response = await fetch('/order_sheets/check_selected', {
        method: 'GET',
        headers: {
          'Accept': 'application/json',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
        }
      });
      
      if (response.ok) {
        const data = await response.json();
        
        if (data.has_selected) {
          // Download CSV when sheets are selected
          window.location.href = url;
        } else {
          // Show flash message without page reload
          this.showFlashMessage('Please select at least one order sheet to generate a CSV.');
        }
      }
    } catch (error) {
      console.error("Error checking selected sheets:", error);
      this.showFlashMessage('An error occurred while checking selected sheets.');
    }
  }
}
