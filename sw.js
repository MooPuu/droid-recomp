// DroidRecomp Progressive Web App Service Worker (v3.0.0)
// Offline-ready Stale-While-Revalidate caching for app shell, catalogs, and boxarts

const CACHE_SHELL = 'droidrecomp-shell-v3.0.0';
const CACHE_IMAGES = 'droidrecomp-images-v3.0.0';

const SHELL_ASSETS = [
  './',
  './index.html',
  './styles.css?v=3.0.0',
  './catalog.js?v=3.0.0',
  './emulators.js?v=3.0.0',
  './package_registry.js?v=3.0.0',
  './hashes.js?v=3.0.0',
  './app.js?v=3.0.0',
  './manifest.json',
  './favicon.svg',
  './DroidRecomp Logo.svg',
  './icon-192.png',
  './icon-512.png'
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_SHELL).then((cache) => cache.addAll(SHELL_ASSETS)).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(
        keys
          .filter((key) => key !== CACHE_SHELL && key !== CACHE_IMAGES)
          .map((key) => caches.delete(key))
      )
    ).then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;

  const url = new URL(req.url);

  // Cache cover boxarts & emulator icons with Cache-First + background refresh
  if (req.destination === 'image' || /\.(png|jpg|jpeg|webp|svg)$/i.test(url.pathname)) {
    event.respondWith(
      caches.open(CACHE_IMAGES).then(async (cache) => {
        const cached = await cache.match(req);
        const networkPromise = fetch(req).then((res) => {
          if (res && (res.status === 200 || res.type === 'opaque')) {
            cache.put(req, res.clone());
          }
          return res;
        }).catch(() => cached);
        return cached || networkPromise;
      })
    );
    return;
  }

  // Same-origin App Shell & JSON/JS datasets: Stale-While-Revalidate
  if (url.origin === self.location.origin) {
    event.respondWith(
      caches.open(CACHE_SHELL).then(async (cache) => {
        const cached = await cache.match(req);
        const fetchPromise = fetch(req).then((res) => {
          if (res && res.status === 200) {
            cache.put(req, res.clone());
          }
          return res;
        }).catch(() => cached);
        return cached || fetchPromise;
      })
    );
  }
});
