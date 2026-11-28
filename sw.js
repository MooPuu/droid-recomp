const CACHE_NAME = 'droidrecomp-liquid-glass-v5.1.0';
const SHELL_ASSETS = [
  './',
  './index.html',
  './styles.css?v=5.1.0',
  './svg_icons.js?v=5.1.0',
  './catalog.js?v=5.1.0',
  './emulators.js?v=5.1.0',
  './package_registry.js?v=5.1.0',
  './hashes.js?v=5.1.0',
  './web_features.js?v=5.1.0',
  './app.js?v=5.1.0',
  './manifest.json',
  './favicon.svg',
  './DroidRecomp Logo.svg'
];

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(SHELL_ASSETS)).catch(() => {})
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

  // Boxarts & SVG icons: Cache-First with background refresh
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

  // HTML, CSS & JS Shell: Network-First so UI updates always appear immediately!
  event.respondWith(
    fetch(req).then((res) => {
      if (res && res.ok) {
        const copy = res.clone();
        caches.open(CACHE_NAME).then((cache) => cache.put(req, copy));
      }
      return res;
    }).catch(() => caches.match(req))
  );
});
