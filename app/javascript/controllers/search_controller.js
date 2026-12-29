import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["item", "empty"];

  filter({ target }) {
    const query = target.value.normalize("NFD").replace(/\p{M}/gu, "").toLowerCase().trim();
    this.itemTargets.forEach((item) => (item.hidden = !item.dataset.searchText.includes(query)));
    this.emptyTarget.hidden = this.itemTargets.some((item) => !item.hidden);
  }
}
