const CACHE_NAME = 'droidrecomp-v4.0.0';
const SHELL_ASSETS = [
  './',
  './index.html',
  './styles.css?v=4.0.0',
  './svg_icons.js?v=4.0.0',
  './catalog.js?v=4.0.0',
  './emulators.js?v=4.0.0',
  './package_registry.js?v=4.0.0',
  './hashes.js?v=4.0.0',
  './web_features.js?v=4.0.0',
  './app.js?v=4.0.0',
  './manifest.json',
  './favicon.svg',
  './DroidRecomp Logo.svg'
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(SHELL_ASSETS)).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(keys.filter((k) => k !== CACHE_NAME).map((k) => caches.delete(k)))
    ).then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);

  if (url.hostname === 'api.github.com') return;

  if (url.pathname.includes('/covers/') || url.pathname.includes('/icons/') || /\.(png|jpg|jpeg|webp|svg)$/i.test(url.pathname)) {
    event.respondWith(
      caches.open(CACHE_NAME).then(async (cache) => {
        const cached = await cache.match(req);
        const netPromise = fetch(req).then((res) => {
          if (res && res.ok) cache.put(req, res.clone());
          return res;
        }).catch(() => cached);
        return cached || netPromise;
      })
    );
    return;
  }

  event.respondWith(
    caches.open(CACHE_NAME).then(async (cache) => {
      const cached = await cache.match(req);
      const netPromise = fetch(req).then((res) => {
        if (res && res.ok) cache.put(req, res.clone());
        return res;
      }).catch(() => cached);
      return cached || netPromise;
    })
  );
});
