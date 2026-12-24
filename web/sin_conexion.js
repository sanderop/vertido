// Guarda la app completa para usarla sin internet.
// herramientas/publicar_web.py reemplaza VERSION y ARCHIVOS al compilar.
const VERSION = 'desarrollo';
const ARCHIVOS = [];

self.addEventListener('install', (e) => {
  e.waitUntil((async () => {
    const cache = await caches.open(VERSION);
    await cache.addAll(ARCHIVOS.map((a) => new Request(a, { cache: 'reload' })));
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (e) => {
  e.waitUntil((async () => {
    for (const c of await caches.keys()) if (c !== VERSION) await caches.delete(c);
    await self.clients.claim();
  })());
});

// Primero la red, para recibir versiones nuevas; sin red, lo guardado.
self.addEventListener('fetch', (e) => {
  const url = new URL(e.request.url);
  if (e.request.method !== 'GET' || url.origin !== location.origin) return;
  e.respondWith((async () => {
    try {
      const r = await fetch(e.request);
      if (r.ok) return r;
      return (await caches.match(e.request, { ignoreSearch: true })) ?? r;
    } catch (error) {
      const guardado = await caches.match(
        e.request.mode === 'navigate' ? './' : e.request, { ignoreSearch: true });
      if (guardado) return guardado;
      throw error;
    }
  })());
});
