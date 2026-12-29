const CACHE = "mis-pesos-v1";
const NETWORK_TIMEOUT_MS = 5000;

self.addEventListener("install", (event) => {
  event.waitUntil(caches.open(CACHE).then((cache) => cache.addAll(["/", "/workouts", "/exercises"])));
  self.skipWaiting();
});

self.addEventListener("activate", (event) => {
  event.waitUntil(deleteOldCaches().then(() => self.clients.claim()));
});

self.addEventListener("fetch", (event) => {
  const isSameOrigin = new URL(event.request.url).origin === location.origin;
  if (event.request.method === "GET" && isSameOrigin) event.respondWith(networkThenCache(event.request));
});

async function deleteOldCaches() {
  const names = await caches.keys();
  return Promise.all(names.filter((name) => name !== CACHE).map((name) => caches.delete(name)));
}

async function networkThenCache(request) {
  const cache = await caches.open(CACHE);
  try {
    const response = await fetch(request, { signal: AbortSignal.timeout(NETWORK_TIMEOUT_MS) });
    if (response.ok && !response.redirected) await cache.put(request, response.clone());
    return response;
  } catch {
    const lastCopy = await cache.match(request, { ignoreVary: true });
    return lastCopy ?? Response.error();
  }
}
