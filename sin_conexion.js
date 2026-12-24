// Guarda la app completa para usarla sin internet.
// herramientas/publicar_web.py reemplaza VERSION y ARCHIVOS al compilar.
const VERSION = 'dcf7507e4d6a';
const ARCHIVOS = ["./", ".nojekyll", "assets/AssetManifest.bin", "assets/AssetManifest.bin.json", "assets/FontManifest.json", "assets/assets/fonts/BarlowSemiCondensed-Medium.ttf", "assets/assets/fonts/BarlowSemiCondensed-Regular.ttf", "assets/assets/fonts/BarlowSemiCondensed-SemiBold.ttf", "assets/assets/fonts/OFL.txt", "assets/fonts/MaterialIcons-Regular.otf", "assets/fonts/fallback/Roboto-Regular.ttf", "assets/packages/material_ui/shaders/ink_sparkle.frag", "assets/shaders/ink_sparkle.frag", "assets/shaders/stretch_effect.frag", "canvaskit/canvaskit.js", "canvaskit/canvaskit.wasm", "dispositivo.js", "favicon.png", "flutter.js", "flutter_bootstrap.js", "flutter_service_worker.js", "icons/Icon-180.png", "icons/Icon-192.png", "icons/Icon-512.png", "index.html", "main.dart.js", "manifest.json", "sqlite3.wasm", "version.json"];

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
