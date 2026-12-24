import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vertido/calculo/entradas.dart';
import 'package:vertido/plataforma/dispositivo.dart';
import 'package:vertido/guardado/almacen.dart';
import 'package:vertido/inicio.dart';
import 'package:vertido/main.dart';
import 'package:vertido/temporizador/cronometro.dart';

/// Teléfono de mentira: anota lo que se le pide.
class DispositivoFalso implements Dispositivo {
  final avisos = <(Aviso, bool)>[];
  bool activa = false;

  @override
  Future<void> avisar(Aviso aviso, {required bool sonido}) async =>
      avisos.add((aviso, sonido));

  @override
  Future<void> pantallaActiva(bool activa) async => this.activa = activa;
}

class Mundo {
  Mundo(this.almacen, this.dispositivo);
  final Almacen almacen;
  final DispositivoFalso dispositivo;
  DateTime ahora = DateTime(2026, 12, 23, 5, 7);
}

/// Abre la app completa con base de datos en memoria y reloj controlado.
Future<Mundo> abrirApp(
  WidgetTester tester, {
  Entradas? entradas,
  Future<void> Function(Almacen)? antes,
}) async {
  tester.view.physicalSize = const Size(412, 892);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  sqfliteFfiInit();
  final almacen = await Almacen.abrir(
    databaseFactoryFfiNoIsolate,
    inMemoryDatabasePath,
  );
  addTearDown(almacen.cerrar);
  if (entradas != null) await almacen.recordar(entradas);
  await antes?.call(almacen);
  final mundo = Mundo(almacen, DispositivoFalso());
  await tester.pumpWidget(
    App(
      inicio: Inicio(
        almacen: almacen,
        arranque: await leerArranque(almacen),
        dispositivo: mundo.dispositivo,
        ahora: () => mundo.ahora,
      ),
    ),
  );
  return mundo;
}

/// Avanza a la vez el reloj de la app y el de la prueba.
Future<void> avanzar(WidgetTester tester, Mundo m, int segundos) async {
  for (var i = 0; i < segundos * 10; i++) {
    m.ahora = m.ahora.add(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> cargarFuentes() async {
  final raiz = Platform.environment['FLUTTER_ROOT']!;
  Future<ByteData> leer(String r) async =>
      ByteData.sublistView(await File(r).readAsBytes());
  final barlow = FontLoader('Barlow');
  for (final p in ['Regular', 'Medium', 'SemiBold']) {
    barlow.addFont(leer('assets/fonts/BarlowSemiCondensed-$p.ttf'));
  }
  await barlow.load();
  await (FontLoader('MaterialIcons')..addFont(
        leer(
          '$raiz/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        ),
      ))
      .load();
}
