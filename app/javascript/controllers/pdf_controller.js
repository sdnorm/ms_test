import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="pdf"
export default class extends Controller {
  static targets = ['checkbox', 'btn']

  connect() {
    if(document.getElementById("order_sheet_checkbox_master")) {
      debugger
      const masterCheckbox = document.querySelector(".order_sheet_checkbox_master")
      const checkboxes = document.querySelectorAll(".order_sheet_checkbox")
      const checkedBoxes = []

      checkboxes.forEach((checkbox) => {
        if (checkbox.checked) {
          checkedBoxes.push(checkbox.value)
        }
      })

      if (checkedBoxes.length === checkboxes.length) {
        masterCheckbox.checked = true
      }
    }
  }

  bulkGenerate(event) {
    event.preventDefault()
    const checkboxes = document.querySelectorAll(".order_sheet_checkbox")
    const button = this.btnTarget
    const spinner = document.querySelector("#pdf-spinner")

    const orderSheetIds = Array.from(checkboxes)
                               .filter((checkbox) => checkbox.checked)
                               .map((checkbox) => checkbox.value)

    if (orderSheetIds.length > 0) {
      button.disabled = true
      spinner.classList.toggle('hidden')

      document.querySelector("#flash").innerHTML = `
      <div class="notice notice-warning" role="alert">
        <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5 mr-2" viewBox="0 0 20 20" fill="currentColor">
          <path fill-rule="evenodd" d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-7-4a1 1 0 11-2 0 1 1 0 012 0zM9 9a1 1 0 000 2v3a1 1 0 001 1h1a1 1 0 100-2v-3a1 1 0 00-1-1H9z" clip-rule="evenodd" />
        </svg>
        <p class="mr-2">We're generating those PDFs for you! </p>
        <svg width="18" height="18" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><style>.spinner_P7sC{transform-origin:center;animation:spinner_svv2 .75s infinite linear}@keyframes spinner_svv2{100%{transform:rotate(360deg)}}</style><path d="M10.14,1.16a11,11,0,0,0-9,8.92A1.59,1.59,0,0,0,2.46,12,1.52,1.52,0,0,0,4.11,10.7a8,8,0,0,1,6.66-6.61A1.42,1.42,0,0,0,12,2.69h0A1.57,1.57,0,0,0,10.14,1.16Z" class="spinner_P7sC h-5 w-5 ml-5"/></svg>
      </div>
      `

      const xhr = new XMLHttpRequest()

      xhr.open("POST", "/order_sheets/generate_pdfs", true)
      xhr.setRequestHeader("Content-Type", "application/json")
      xhr.setRequestHeader("X-CSRF-Token", Rails.csrfToken())
      xhr.responseType = "blob" // Set the response type to Blob

      xhr.onload = function () {
        document.querySelector("#flash").remove()
        button.disabled = false
        spinner.classList.toggle('hidden')

        if (xhr.status === 200) {
          const blob = new Blob([xhr.response], { type: "application/pdf" })
          const dateTime = new Date()
          const formattedDateTime = dateTime.toISOString().replace(/[-:.TZ]/g, "")
          const filename = `BulkOrderSheets-${formattedDateTime}.pdf`
          const url = URL.createObjectURL(blob)
          const a = document.createElement("a")

          a.href = url
          a.download = filename
          a.click()

          // Clean up the URL object
          URL.revokeObjectURL(url)
        }
      }

      xhr.send(JSON.stringify({ order_sheet_ids: orderSheetIds }))
    } else { alert('Select order sheets by checking the boxes next to the Sheet #.') }
  }

  toggleCheckboxes(event) {
    const masterCheckbox = document.querySelector(".order_sheet_checkbox_master")
    const checkboxes = document.querySelectorAll(".order_sheet_checkbox")

    const isChecked = masterCheckbox.checked
    const selectedBoxes = []
    const unselectedBoxes = []

    checkboxes.forEach((checkbox) => {
      checkbox.checked = isChecked
      if (checkbox.checked) {
        selectedBoxes.push(parseInt(checkbox.value))
      } else {
        unselectedBoxes.push(parseInt(checkbox.value))
      }
    })

    Rails.ajax({
      url: `/order_sheets/selected_checkboxes?selected_ids=${selectedBoxes}&deselected_ids=${unselectedBoxes}`,
      type: 'post',
      error: console.log(this)
    })
  }

  deselectCheckboxes(event) {
    const checkboxes = document.querySelectorAll(".order_sheet_checkbox")
    const unselectedBoxes = []

    checkboxes.forEach((checkbox) => {
      if (checkbox.checked) {
        checkbox.checked = false
        document.querySelector(".order_sheet_checkbox_master").checked = false
        unselectedBoxes.push(parseInt(checkbox.value))
      }
    })

    Rails.ajax({
      url: `/order_sheets/selected_checkboxes?selected_ids=&deselected_ids=${unselectedBoxes}`,
      type: 'post',
      error: console.log(this)
    })
  }
}
