# Plan

Orden: `calculo` → `ajuste` → `guardado` → `calculadora` → `temporizador` → APK.
El cálculo va primero porque todo depende de él y se prueba sin teléfono.

| Riesgo | Mitigación |
|---|---|
| Sin emulador aquí | Pruebas de widgets y capturas renderizadas; prueba final en teléfono real |
| Tiempos y dosis máximas estimados | Todos en `lib/calculo/metodos.dart` y `preparacion.dart`, fáciles de ajustar |
| Perder la llave de firma | Se entrega aparte; sin ella no se puede actualizar la app instalada |
