import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="auto-submit"
export default class extends Controller {
  static targets = ["form"]
  
  connect() {
    this.timeout = null
  }

  submit() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      this.element.requestSubmit()
    }, 300) // 300ms debounce delay
  }

  submitNow() {
    // For dropdowns and checkboxes, submit immediately without debounce
    clearTimeout(this.timeout)
    this.element.requestSubmit()
  }
}
