# Bitácora, 2026-12-23

| Acción | Razón |
|---|---|
| Cálculo en Dart puro, sin Flutter | Se prueba entero sin teléfono y no depende de la interfaz |
| El método decide si hay inmersión; no es un tipo de vertido | Hace imposible elegir un vertido incompatible |
| Máximo de agua en Clever, Switch y prensa | Con ratios altos la dosis cabía pero el agua rebosaba |
| 4:6 cada 45 s | Es el intervalo del método original |
| El temporizador compara horas, no cuenta pulsos | Sigue correcto si la app pasa a segundo plano |
| Avisos con más de 1.5 s de retraso se descartan | Al volver a la app no suenan todos juntos |
| Vibración, tono y pantalla activa en Kotlin propio | Evita tres dependencias |
| Orientación solo vertical | Se usa apoyado junto a la báscula |
| Color café solo donde representa café | Un único acento, cobalto, para lo que se toca |
| Borrar ofrece deshacer | Más rápido que confirmar cada vez |
| Mutador propio (`herramientas/mutador.py`) | No había un mutador de Dart a mano; reveló pruebas faltantes de duración y drenaje |

## Sin comprobar

- Vibración, sonido y pantalla activa en un teléfono real: aquí no hay emulador.
- Dosis máximas, tiempos de drenaje y ritmo de vertido: son estimaciones.

## Imagen objetivo

`/ui-taste` pide una imagen antes de programar. No había generador de imágenes, así que la guía fue la especificación y se revisaron capturas de cada pantalla (`test/capturas`).

## V1.1: editar vertidos

| Acción | Razón |
|---|---|
| El agua editada se guarda como proporción | Al cambiar la dosis, la receta propia sigue sirviendo |
| Mover un paso corre los siguientes | Conserva el ritmo sin editar cada tiempo |
| Mismas tablas de datos | Las recetas de la 1.0 se abren sin conversión |

## Versión web

| Acción | Razón |
|---|---|
| SQLite también en el navegador | Mismo código de guardado que en Android |
| Motor y fuentes servidos desde el propio sitio | Funciona sin conexión y sin pedir nada a terceros |
| Rama `gh-pages` con el sitio compilado | No depende de permisos para automatizaciones |
| Los avisos flotan sobre el botón Preparar | Lo tapaban unos segundos; se vio probando en el navegador |

Probada en Chrome, con y sin conexión. Falta Safari en un iPhone real.
