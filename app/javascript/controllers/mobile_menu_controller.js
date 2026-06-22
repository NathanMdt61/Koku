import { Controller } from "@hotwired/stimulus"

// Affiche/cache le menu de navigation replié sur mobile (burger).
export default class extends Controller {
  static targets = ["panel"]

  toggle() {
    this.panelTarget.classList.toggle("hidden")
  }
}
