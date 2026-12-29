import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["input", "form"];

  step({ params }) {
    this.set(Number(this.inputTarget.value) + params.by);
  }

  choose({ params }) {
    this.set(params.value);
    this.element.scrollIntoView({ block: "start" });
  }

  submit() {
    clearTimeout(this.timer);
    this.timer = setTimeout(() => this.inputTarget.value && this.formTarget.requestSubmit(), 200);
  }

  set(value) {
    this.inputTarget.value = Math.min(120, Math.max(5, value));
    this.submit();
  }

  disconnect() {
    clearTimeout(this.timer);
  }
}
