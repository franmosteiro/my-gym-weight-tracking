import { Controller } from "@hotwired/stimulus";

const SVG = "http://www.w3.org/2000/svg";
const HEIGHT = 240;
const MARGIN = { top: 30, right: 18, bottom: 30, left: 50 };
const GRID_STEPS = [1, 2.5, 5, 10, 20, 50, 100];
const formatter = new Intl.NumberFormat("es-ES", { maximumFractionDigits: 1 });

export default class extends Controller {
  static targets = ["svg", "tooltip", "tooltipValue", "tooltipLabel"];
  static values = { points: Array, trend: Array };

  connect() {
    this.selected = -1;
    this.resizeObserver = new ResizeObserver(() => this.draw());
    this.resizeObserver.observe(this.svgTarget);
  }

  disconnect() {
    this.resizeObserver.disconnect();
  }

  point({ clientX }) {
    const x = clientX - this.svgTarget.getBoundingClientRect().left;
    const distances = this.pointsValue.map((_, index) => Math.abs(this.x(index) - x));
    this.select(distances.indexOf(Math.min(...distances)));
  }

  move({ key }) {
    const direction = { ArrowLeft: -1, ArrowRight: 1 }[key];
    if (direction) this.select(Math.max(0, Math.min(this.lastIndex, this.selected + direction)));
  }

  clear() {
    this.select(-1);
  }

  select(index) {
    this.selected = index;
    this.draw();
    this.tooltipTarget.hidden = index < 0;
    if (index < 0) return;

    const { kg, label } = this.pointsValue[index];
    this.tooltipValueTarget.textContent = `${formatter.format(kg)} kg`;
    this.tooltipLabelTarget.textContent = label;
    const width = this.tooltipTarget.offsetWidth;
    this.tooltipTarget.style.left = `${Math.max(0, Math.min(this.width - width, this.x(index) - width / 2))}px`;
  }

  draw() {
    this.width = this.svgTarget.clientWidth;
    if (!this.width) return;

    this.fitScale();
    this.svgTarget.setAttribute("viewBox", `0 0 ${this.width} ${HEIGHT}`);
    this.svgTarget.replaceChildren(
      ...this.grid(),
      ...this.trendLine(),
      this.progressLine(),
      ...this.crosshair(),
      ...this.dots(),
      ...this.endLabels(),
    );
  }

  fitScale() {
    const kilos = this.pointsValue.map(({ kg }) => kg);
    const [lowest, highest] = [Math.min(...kilos), Math.max(...kilos)];
    this.gridStep = GRID_STEPS.find((step) => (highest - lowest) / step <= 4) ?? 200;
    this.low = Math.floor(lowest / this.gridStep) * this.gridStep;
    this.high = Math.ceil(highest / this.gridStep) * this.gridStep;
    if (this.low !== this.high) return;

    this.low -= this.gridStep;
    this.high += this.gridStep;
  }

  x(index) {
    const positions = this.pointsValue.map(({ day }, order) => (this.timed ? day : order));
    const span = positions[this.lastIndex] - positions[0] || 1;
    return MARGIN.left + ((positions[index] - positions[0]) / span) * (this.width - MARGIN.left - MARGIN.right);
  }

  y(kg) {
    return MARGIN.top + ((this.high - kg) / (this.high - this.low)) * (HEIGHT - MARGIN.top - MARGIN.bottom);
  }

  grid() {
    const count = Math.round((this.high - this.low) / this.gridStep) + 1;
    return Array.from({ length: count }, (_, index) => this.low + index * this.gridStep).flatMap((kg) => [
      this.svgNode("line", { x1: 40, x2: this.width, y1: this.y(kg), y2: this.y(kg), class: "stroke-base-300" }),
      this.text(formatter.format(kg), { x: 0, y: this.y(kg) + 4 }),
    ]);
  }

  trendLine() {
    if (!this.trendValue.length) return [];

    const [first, last] = this.trendValue;
    return [
      this.svgNode("line", {
        x1: this.x(0),
        x2: this.x(this.lastIndex),
        y1: this.y(first),
        y2: this.y(last),
        class: "stroke-base-content/60",
        "stroke-width": 1.5,
        "stroke-dasharray": "5 5",
      }),
    ];
  }

  progressLine() {
    const points = this.pointsValue.map(({ kg }, index) => `${this.x(index)},${this.y(kg)}`).join(" ");
    return this.svgNode("polyline", {
      points,
      class: "fill-none stroke-primary",
      "stroke-width": 2.5,
      "stroke-linejoin": "round",
    });
  }

  crosshair() {
    if (this.selected < 0) return [];

    const x = this.x(this.selected);
    return [
      this.svgNode("line", {
        x1: x,
        x2: x,
        y1: MARGIN.top,
        y2: HEIGHT - MARGIN.bottom,
        class: "stroke-base-content/60",
      }),
    ];
  }

  dots() {
    return this.pointsValue.map(({ kg }, index) =>
      this.svgNode("circle", {
        cx: this.x(index),
        cy: this.y(kg),
        r: index === this.selected ? 7 : 5,
        class: "fill-primary stroke-base-100",
        "stroke-width": 2,
      }),
    );
  }

  endLabels() {
    return [0, this.lastIndex].flatMap((index) => {
      const { kg, label } = this.pointsValue[index];
      const anchor = index ? "end" : "start";
      const dateText = this.timed ? label : index ? "Última" : "Primera";
      return [
        this.text(formatter.format(kg), {
          x: this.x(index),
          y: this.y(kg) - 13,
          "text-anchor": anchor,
          class: "fill-base-content text-sm font-bold",
        }),
        this.text(dateText, { x: this.x(index), y: HEIGHT - 6, "text-anchor": anchor }),
      ];
    });
  }

  text(content, attributes) {
    const node = this.svgNode("text", { class: "fill-base-content/70 text-[13px]", ...attributes });
    node.textContent = content;
    return node;
  }

  svgNode(name, attributes) {
    const node = document.createElementNS(SVG, name);
    Object.entries(attributes).forEach(([key, value]) => node.setAttribute(key, value));
    return node;
  }

  get timed() {
    return this.pointsValue.every(({ day }) => day);
  }

  get lastIndex() {
    return this.pointsValue.length - 1;
  }
}
