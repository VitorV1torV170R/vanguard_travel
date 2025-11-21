import { Controller } from "@hotwired/stimulus"

// data-controller="airport-autocomplete"
// Targets: input, list, hidden
export default class extends Controller {
  static targets = ["input", "list", "hidden"]
  static values = { fieldName: String }

  connect() {
    this.debounceTimer = null
    if (this.hasInputTarget) {
      // Clear hidden id when user types to avoid stale selection
      this.inputTarget.addEventListener('input', () => {
        if (this.hasHiddenTarget) this.hiddenTarget.value = ''
      })

      // On blur, try to resolve the current input value to an airport automatically
      // This helps when the user types but doesn't click a suggestion.
      // It will select the first close match or exact code match.
      this.inputTarget.addEventListener('blur', () => {
        // small timeout to allow click selection to process
        setTimeout(() => this.resolveOnBlur(), 150)
      })
    }
  }

  search(event) {
    clearTimeout(this.debounceTimer)
    const q = this.inputTarget.value.trim()
    if (!q) { this.hideList(); return }

    this.debounceTimer = setTimeout(() => {
      fetch(`/airports/search?q=${encodeURIComponent(q)}`)
        .then(r => r.json())
        .then(json => this.showResults(json))
        .catch(() => this.hideList())
    }, 200)
  }

  
  async resolveOnBlur() {
    const q = this.inputTarget.value.trim()
    if (!q) return
    try {
      const res = await fetch(`/airports/search?q=${encodeURIComponent(q)}`)
      const json = await res.json()
      if (!json || json.length === 0) return
      // if exact code match, pick it; otherwise if single result, pick it
      let pick = json.find(a => a.code && a.code.toLowerCase() === q.toLowerCase())
      if (!pick && json.length === 1) pick = json[0]
      if (pick) this.selectItem(pick)
    } catch (e) {
      // ignore
    }
  }

  showResults(results) {
    if (!results || results.length === 0) { this.hideList(); return }
    this.listTarget.innerHTML = ''
    results.forEach(r => {
      const el = document.createElement('div')
      el.className = 'autocomplete-item'
      el.style.padding = '6px 8px'
      el.style.cursor = 'pointer'
      el.textContent = r.display
      el.dataset.id = r.id
      el.dataset.code = r.code
      el.dataset.name = r.name
      el.dataset.city = r.city
      el.dataset.country = r.country
      el.addEventListener('click', () => this.selectItem(r))
      this.listTarget.appendChild(el)
    })
    this.listTarget.style.display = 'block'
  }

  hideList() {
    if (this.hasListTarget) this.listTarget.style.display = 'none'
  }

  selectItem(item) {
    // set input display and hidden id
    if (this.hasInputTarget) this.inputTarget.value = item.display
    if (this.hasHiddenTarget) this.hiddenTarget.value = item.id
    this.hideList()
    // dispatch a custom event to allow other code to react (fieldNameValue indicates origin/destination)
    try {
      const ev = new CustomEvent('airport-selected', { detail: { field: this.fieldNameValue, id: item.id, code: item.code }, bubbles: true })
      this.element.dispatchEvent(ev)
    } catch (e) {
      // ignore if CustomEvent not supported
    }
  }
}
