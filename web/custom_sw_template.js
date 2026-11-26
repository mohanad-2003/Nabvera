'use strict';

// The browser fetches app resources directly using the Firebase cache headers.
self.addEventListener('install', (event) => {
  event.waitUntil(self.skipWaiting());
});

self.addEventListener('activate', (event) => {
  // Evict only the Cache Storage entries created by older Flutter builds.
  const legacyCaches = ['flutter-app-cache', 'flutter-temp-cache', 'flutter-app-manifest'];
  event.waitUntil(
    Promise.allSettled(legacyCaches.map((name) => caches.delete(name)))
      .then(() => self.clients.claim()),
  );
});
