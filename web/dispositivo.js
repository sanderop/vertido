// Pantalla activa, vibración y sonido en el navegador.
window.vertido = (() => {
  let audio = null;
  let bloqueo = null;
  let quiereActiva = false;

  // Safari solo deja sonar si el audio se activó con un toque.
  const activarAudio = () => {
    const Audio = window.AudioContext || window.webkitAudioContext;
    if (!Audio) return;
    audio ??= new Audio();
    if (audio.state !== 'running') audio.resume().catch(() => {});
  };
  for (const evento of ['touchend', 'pointerup', 'click']) {
    window.addEventListener(evento, activarAudio, { capture: true, passive: true });
  }

  const tono = (frecuencia, inicio, duracion) => {
    const oscilador = audio.createOscillator();
    const volumen = audio.createGain();
    const t = audio.currentTime + inicio;
    oscilador.frequency.value = frecuencia;
    volumen.gain.setValueAtTime(0.0001, t);
    volumen.gain.exponentialRampToValueAtTime(0.5, t + 0.01);
    volumen.gain.exponentialRampToValueAtTime(0.0001, t + duracion);
    oscilador.connect(volumen).connect(audio.destination);
    oscilador.start(t);
    oscilador.stop(t + duracion);
  };

  const pedirBloqueo = async () => {
    if (!quiereActiva || bloqueo || !navigator.wakeLock) return;
    try {
      const nuevo = await navigator.wakeLock.request('screen');
      if (!quiereActiva) return void nuevo.release();
      bloqueo = nuevo;
      nuevo.addEventListener('release', () => { bloqueo = null; });
    } catch { /* Ahorro de batería o navegador sin soporte. */ }
  };
  // El navegador suelta el bloqueo al ocultar la página.
  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'visible') pedirBloqueo();
  });

  return {
    pantallaActiva(activa) {
      quiereActiva = activa;
      if (activa) pedirBloqueo();
      else bloqueo?.release();
    },
    avisar(paso, sonido) {
      navigator.vibrate?.(paso ? [250, 120, 250] : 120);
      if (!sonido || audio?.state !== 'running') return;
      if (paso) { tono(880, 0, 0.2); tono(1175, 0.22, 0.35); }
      else tono(660, 0, 0.15);
    },
  };
})();

// Pide que el navegador no borre las recetas por falta de espacio.
navigator.storage?.persist?.().catch(() => {});

if ('serviceWorker' in navigator && location.protocol === 'https:' || location.hostname === 'localhost') {
  navigator.serviceWorker?.register('sin_conexion.js').catch(() => {});
}
