import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["list", "template", "row"];

  add() {
    const html = this.templateTarget.innerHTML.replaceAll("NEW_ROW", Date.now());
    this.listTarget.insertAdjacentHTML("beforeend", html);
    this.listTarget.lastElementChild.querySelector("input:not([type=hidden])").focus();
  }

  remove({ target }) {
    const row = this.rowTargets.find((candidate) => candidate.contains(target));
    const destroyField = row.querySelector("[name$='[_destroy]']");
    if (!destroyField) return row.remove();

    destroyField.value = "1";
    row.hidden = true;
  }
}
