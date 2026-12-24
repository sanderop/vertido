# Vertido

App para Android y navegador que sirve para calcular y guiar preparaciones de café filtrado. Funciona sin internet.

- `SPEC.md`: qué hace y con qué reglas
- `GLOSARIO.md`: términos del dominio
- `BITACORA.md`: decisiones y razones

## Compilar

```
flutter pub get
flutter test
flutter build apk --release --target-platform android-arm,android-arm64
```

Hecha con Flutter 3.50.4. La firma usa `android/key.properties` y `android/vertido.jks`, que no están en el repositorio. Sin ellos se firma con la llave de depuración.

Versión web, en `build/web` y utilizable sin conexión:

```
python3 herramientas/publicar_web.py /vertido/
```

Se publica en GitHub Pages desde la rama `gh-pages`.

Dosis máximas, moliendas y temperaturas: `lib/calculo/metodos.dart`.
Tiempos de vertido: `lib/calculo/preparacion.dart`.

Fuente Barlow, licencia SIL OFL 1.1 (`assets/fonts/OFL.txt`).
