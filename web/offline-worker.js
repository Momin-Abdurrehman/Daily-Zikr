// Flutter embeds a new build version in this worker's registration URL.
const prefix = 'daily-zikr-web-';
const cacheName = prefix + new URL(self.location.href).searchParams.get('v');
const base = self.registration.scope;
const index = new URL('index.html', base).href;
const favicon = new URL('favicon.png?v=2', base).href;
const bootstrap = new URL('flutter_bootstrap.js', base).href;

self.addEventListener('install', event => {
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    await cache.addAll([index, bootstrap, favicon].map(url => new Request(url, { cache: 'reload' })));
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    await self.clients.claim();
    for (const key of await caches.keys()) {
      if (key.startsWith(prefix) && key !== cacheName) await caches.delete(key);
    }
  })());
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET' || !request.url.startsWith(base)) return;
  const url = new URL(request.url);
  // Always check the entry points for a newer build when online.
  if (request.mode === 'navigate' || url.pathname === new URL(bootstrap).pathname) {
    event.respondWith(fetch(request).catch(() => caches.open(cacheName)
      .then(cache => cache.match(request.mode === 'navigate' ? index : bootstrap))));
    return;
  }

  const file = request.url.slice(base.length).split('?')[0];
  if (!/^(assets\/|canvaskit\/|icons\/|main\.dart\.(?:js|mjs|wasm)$|manifest\.json$|favicon\.png$)/.test(file)) return;
  // Cache only the engine, fonts and content this browser actually uses.
  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    const cached = await cache.match(request);
    if (cached) return cached;
    const response = await fetch(request, { cache: 'reload' });
    if (response.status === 200) {
      event.waitUntil(cache.put(request, response.clone()).catch(() => {}));
    }
    return response;
  })());
});
