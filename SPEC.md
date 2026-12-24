# Spec: App de preparación de café, V1.1

Estado: **aprobada** el 2026-12-23. Nombre provisional: Vertido.

## 1. Objetivo

App Android para calcular y guiar una preparación de café filtrado. Eliges ratio y dosis (o tazas), método, molienda y tipo de vertido. La app te da cada vertido con tiempo, agua y temperatura, y te guía con un temporizador.

Usuario: quien prepara café en casa con báscula. Funciona sin internet, sin cuenta y en español.

## 2. Módulos y orden de construcción

Es una sola app pequeña, así que va en una sola spec con módulos separados.

| Módulo | Responsabilidad | Depende de |
|---|---|---|
| `calculo` | Dosis, agua, vertidos, bypass, tandas, temperatura | ninguno |
| `calculadora` | Pantalla para elegir opciones y ver la receta | calculo |
| `temporizador` | Cronómetro guiado con avisos | calculo |
| `guardado` | Recetas favoritas e historial con notas | calculo |
| `ajuste` | Sugerencias según el resultado en taza | calculo, guardado |

## 3. Requisitos

### 3.1 Entradas

| Entrada | Valores | Por defecto |
|---|---|---|
| Calcular por | Gramos de café, o tazas y ml por taza | Gramos |
| Ratio | 1:10 a 1:20, pasos de 0.5 | 1:16 |
| Método | Ver 3.4 | V60 02 |
| Molienda que tienes | Fina, media-fina, media, media-gruesa, gruesa | Media |
| Tueste | Claro, medio, oscuro | Medio |
| Tipo de vertido | Ver 3.3 | 3 vertidos |
| Bypass | Sí o no, con ratio de cama ajustable | No |

### 3.2 Fórmulas

- Agua total = café × ratio
- En taza = agua total − 2 × café (el café retiene unos 2 g de agua por gramo)
- Por tazas: café = (tazas × ml) ÷ (ratio − 2), redondeado hacia arriba a 0.5 g
- Bypass: agua por la cama = café × ratio de cama. El resto va directo a la jarra. Ratio de cama por defecto = ratio final − 2, mínimo 1:10
- Los vertidos se muestran acumulados, como los lee la báscula, y también por vertido. Se redondea a 1 g y el último siempre cierra en el total exacto

### 3.3 Tipos de vertido

Bloom = 2.5 × café, salvo en 4:6. Intervalo = (15 + gramos de café) segundos, entre 30 y 60, redondeado a 5 s.

| Tipo | Estructura | En taza |
|---|---|---|
| 3 vertidos | Bloom 45 s + 3 iguales | Equilibrado |
| 4:6 | 40 % en 2 vertidos + 60 % en 1, 2 o 3, cada 45 s | Ajustable |
| Único continuo | Bloom 45 s + uno solo a unos 4 g/s | Limpio, menos cuerpo |
| Pulsos cortos | Bloom 45 s + 6 iguales cada 20 s | Más intenso |
| Bloom largo | Bloom 90 s + 2 iguales | Más redondo |
| Inmersión | Toda el agua al inicio y espera | Más cuerpo |

Opciones del 4:6:

- **Sabor**, primer vertido dentro del 40 %: dulce 40 %, neutro 50 %, ácido 60 %
- **Fuerza**, vertidos del 60 %: suave 1, media 2, fuerte 3. Más vertidos dan más fuerza

### 3.4 Métodos

Dosis máximas: valores iniciales prudentes, por validar con uso real. Viven en una sola tabla del código.

| Método | Dosis máx. | Molienda sugerida | Vertidos |
|---|---|---|---|
| V60 01 | 20 g | Media-fina | Todos menos inmersión |
| V60 02 | 36 g | Media-fina a media | Todos menos inmersión |
| Origami S | 20 g | Media-fina | Todos menos inmersión |
| Origami M | 36 g | Media-fina a media | Todos menos inmersión |
| Kalita 155 | 20 g | Media | Todos menos inmersión |
| Kalita 185 | 36 g | Media | Todos menos inmersión |
| Chemex 6 tazas | 50 g | Media-gruesa | Todos menos inmersión |
| Clever | 25 g | Media | Inmersión, abre a 3:00 |
| Hario Switch 02 | 15 g | Media | Inmersión, abre a 2:00 |
| Prensa francesa 1 L | 60 g | Gruesa | Inmersión, baja el émbolo a 4:00 |

- Para 4:6 la molienda sugerida es media-gruesa en cualquier cono
- Si la dosis supera el máximo, avisa y divide en tandas iguales
- El bypass no aplica a los métodos de inmersión
- Los métodos de inmersión también tienen un máximo de agua, para no rebosar: Clever 450 g, Switch 240 g, prensa 900 g. Si se supera, también divide en tandas

### 3.5 Temperatura y molienda

| Tueste | Temperatura |
|---|---|
| Claro | 94 °C |
| Medio | 92 °C |
| Oscuro | 87 °C |

Si tu molienda es más fina que la sugerida, la app baja 2 °C, avisa del riesgo de atasco y propone activar bypass o usar menos vertidos. Lo propone, no lo cambia sola. La temperatura se puede ajustar a mano en pasos de 2 °C.

### 3.6 Temporizador guiado

- Muestra tiempo, paso actual, peso objetivo en grande y cuenta regresiva al siguiente
- Vibra y suena al empezar cada paso, con preaviso 5 s antes. El sonido se puede apagar
- Pausar, reanudar y reiniciar. La pantalla no se apaga
- Si sales de la app y vuelves, el tiempo sigue siendo correcto
- Al terminar registra el tiempo real de drenaje y ofrece guardar en historial

### 3.7 Edición de vertidos (V1.1)

- Cada paso permite cambiar su tiempo y lo que debe marcar la báscula. El primero siempre empieza en 0:00 y el último siempre cierra en el total
- Mover un tiempo corre los pasos siguientes lo mismo. Separación mínima: 10 s
- Lo sugerido sigue visible junto a cada cambio, y se puede volver a ello
- Al cambiar dosis, ratio o bypass se conservan los tiempos y las proporciones de agua. Al cambiar el tipo de vertido se vuelve a lo sugerido
- Los cambios se guardan con la receta y el historial

### 3.8 Recetas, historial y ajuste

- Receta favorita: nombre y todas las entradas. Se puede abrir, editar y borrar
- Historial: fecha, receta usada, tiempo real, calificación de 1 a 5 y nota de sabor
- Ajuste: eliges un resultado y sugiere **un solo cambio a la vez**, en este orden

| Resultado | Sugerencias en orden |
|---|---|
| Amargo o áspero | Moler más grueso, bajar 2 °C, menos vertidos |
| Ácido o corto | Moler más fino, subir 2 °C, más vertidos |
| Aguado | Bajar el ratio 1 punto, moler más fino |
| Muy fuerte | Subir el ratio 1 punto |
| Se atascó | Moler más grueso, activar bypass, vertido único |

Si marcas "café ya molido", omite las sugerencias de cambiar la molienda.

## 4. Tecnología

- Flutter estable, versión fijada al crear el proyecto. Dart
- Android 8.0 o superior
- Datos locales en SQLite. Sin permiso de internet
- Única dependencia externa: sqflite (SQLite). Pantalla activa, vibración y sonido van en Kotlin propio, unas pocas líneas

## 5. Comandos

```
Dependencias: flutter pub get
Pruebas:      flutter test --coverage
Análisis:     flutter analyze
Formato:      dart format .
APK:          flutter build apk --release
```

## 6. Estructura

```
lib/calculo/        Dart puro, sin Flutter
lib/calculadora/    Pantalla principal
lib/temporizador/   Cronómetro y avisos
lib/guardado/       Recetas e historial
lib/ajuste/         Reglas de sugerencia
test/               Misma estructura que lib/
SPEC.md, GLOSARIO.md, BITACORA.md
```

## 7. Estilo de código

Términos del dominio en español. Tipos inmutables y cálculo en funciones puras.

```dart
/// Agua total en gramos para una dosis y un ratio.
double aguaTotal({required double cafe, required double ratio}) => cafe * ratio;
```

## 8. Pruebas

- Primero la prueba que falla, luego el código
- `calculo` y `ajuste`: pruebas unitarias, cobertura mínima 95 %
- Pantallas: pruebas de los flujos principales
- Temporizador: reloj simulado, incluida la salida y vuelta a la app

Casos de referencia:

| Entrada | Resultado esperado |
|---|---|
| 30 g, 1:16, 3 vertidos | 75 / 210 / 345 / 480 g |
| 30 g, 1:16, 3 vertidos, bypass | 75 / 190 / 305 / 420 g, más 60 g de bypass |
| 20 g, 1:16, 4:6 neutro fuerte | 64 / 128 / 192 / 256 / 320 g |
| 18 g, 1:16.5, 4:6 dulce fuerte | 48 / 119 / 178 / 238 / 297 g |
| 5 tazas de 125 ml, 1:16 | 45 g de café, 720 g de agua |
| 5 tazas de 150 ml, 1:16.5, V60 02 | 52 g y 858 g de agua, en 2 tandas de 26 g |

## 9. Límites

- **Siempre:** pruebas y análisis en verde antes de cada commit; bitácora al día
- **Preguntar antes:** agregar dependencias, cambiar fórmulas o el esquema de datos
- **Nunca:** pedir permisos innecesarios, enviar datos fuera del teléfono, subir la llave de firma al repositorio

## 10. Criterios de éxito

1. Los seis casos de referencia dan exactamente esos resultados
2. En cualquier combinación válida, el último vertido más el bypass suma el agua total
3. No se puede elegir un vertido incompatible con el método
4. El temporizador se desvía menos de 1 s en 5 minutos, incluso al salir y volver
5. Recetas e historial siguen ahí tras cerrar la app
6. Todo funciona en modo avión
7. Se entrega un APK firmado, instalable en Android 8.0 o superior

## 11. Versión web

- Misma app en GitHub Pages, para usarla en iPhone desde la pantalla de inicio
- Los datos quedan en el navegador de cada teléfono; nada se envía
- Tras la primera carga completa funciona sin conexión
- Sonido y pantalla activa según lo permita el navegador. En iPhone no hay vibración

## 12. Fuera de esta versión

- App nativa de iPhone: exige una Mac y firma de Apple
- Avisos con la pantalla bloqueada: exige permisos extra
- Publicación en Google Play: requiere cuenta de desarrollador
- Sincronización en la nube, báscula Bluetooth, inglés, crear o quitar vertidos

## 13. Preguntas abiertas

1. Nombre definitivo de la app
2. Tamaños reales de tus equipos, para ajustar las dosis máximas
