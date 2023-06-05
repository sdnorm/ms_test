import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static targets = ["form"]

  connect() {}

  search() {
    Rails.fire(this.formTarget, "submit")
  }
}
