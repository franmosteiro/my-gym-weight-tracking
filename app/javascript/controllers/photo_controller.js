import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["input", "panel", "preview"];

  show() {
    const [photo] = this.inputTarget.files;
    if (!photo) return;

    URL.revokeObjectURL(this.previewTarget.src);
    this.previewTarget.src = URL.createObjectURL(photo);
    this.panelTarget.hidden = false;
  }
}
