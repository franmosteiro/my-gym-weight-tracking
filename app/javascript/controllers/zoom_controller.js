import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["image"];
  static classes = ["zoomed"];

  toggle({ currentTarget }) {
    const isZoomed = this.imageTarget.classList.toggle(this.zoomedClass);
    currentTarget.setAttribute("aria-pressed", isZoomed);
  }
}
