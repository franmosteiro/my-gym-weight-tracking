import { Controller } from "@hotwired/stimulus";

const LONGEST_SIDE = 1600;
const TARGET_BYTES = 400 * 1024;
const QUALITIES = [0.8, 0.65, 0.5, 0.35];

export default class extends Controller {
  static targets = ["input", "panel", "preview", "status"];

  async compress() {
    const [original] = this.inputTarget.files;
    if (!original) return;

    this.inputTarget.setCustomValidity("Preparando la foto…");
    try {
      const photo = await smallJpeg(original);
      this.replaceFile(photo);
      this.show(photo);
    } catch {
      this.inputTarget.value = "";
      this.statusTarget.textContent = "No he podido leer esta foto. Prueba con otra.";
    } finally {
      this.inputTarget.setCustomValidity("");
    }
  }

  replaceFile(photo) {
    const transfer = new DataTransfer();
    transfer.items.add(new File([photo], "clase.jpg", { type: photo.type }));
    this.inputTarget.files = transfer.files;
  }

  show(photo) {
    this.previewTarget.src = URL.createObjectURL(photo);
    this.panelTarget.hidden = false;
    this.statusTarget.textContent = `Ocupa ${Math.round(photo.size / 1024)} KB. Se guarda con la clase.`;
  }
}

async function smallJpeg(file) {
  const canvas = drawScaled(await loadImage(file));
  for (const quality of QUALITIES) {
    const jpeg = await toJpeg(canvas, quality);
    if (jpeg.size <= TARGET_BYTES || quality === QUALITIES.at(-1)) return jpeg;
  }
}

async function loadImage(file) {
  const image = new Image();
  image.src = URL.createObjectURL(file);
  await image.decode();
  return image;
}

function drawScaled(image) {
  const scale = Math.min(1, LONGEST_SIDE / Math.max(image.naturalWidth, image.naturalHeight));
  const canvas = document.createElement("canvas");
  canvas.width = Math.round(image.naturalWidth * scale);
  canvas.height = Math.round(image.naturalHeight * scale);
  canvas.getContext("2d").drawImage(image, 0, 0, canvas.width, canvas.height);
  return canvas;
}

function toJpeg(canvas, quality) {
  return new Promise((resolve) => canvas.toBlob(resolve, "image/jpeg", quality));
}
