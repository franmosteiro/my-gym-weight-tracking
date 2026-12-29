import "@hotwired/turbo-rails";
import { Application } from "@hotwired/stimulus";
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading";

eagerLoadControllersFrom("controllers", Application.start());

navigator.serviceWorker?.register("/service-worker.js").catch(console.error);
