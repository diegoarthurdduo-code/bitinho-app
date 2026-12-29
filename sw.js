const CACHE_NAME = 'bitinho-static-v1.3.36';
const APP_FILES = [
  './', './index.html', './styles.css', './app.js', './intro.js', './intro.css', './manifest.webmanifest',
  './content/programacao.js', './content/informatica.js', './content/ia.js',
  './supabase/config.js', './supabase/bootstrap.js',
  './assets/bitinho-icon.svg', './assets/codexa-logo.png', './assets/codexa-logo-dark.png'
];
self.addEventListener('install', event => {
  event.waitUntil(caches.open(CACHE_NAME).then(cache => cache.addAll(APP_FILES)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', event => {
  event.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(key => key.startsWith('bitinho-static-') && key !== CACHE_NAME).map(key => caches.delete(key)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET' || new URL(request.url).origin !== self.location.origin) return;
  event.respondWith(fetch(request).then(response => {
    if (response && response.ok && response.type === 'basic') {
      const copy = response.clone();
      caches.open(CACHE_NAME).then(cache => cache.put(request, copy));
    }
    return response;
  }).catch(() => caches.match(request).then(cached => cached || (request.mode === 'navigate' ? caches.match('./index.html') : Response.error()))));
});
