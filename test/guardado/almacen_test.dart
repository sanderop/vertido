import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vertido/ajuste/ajuste.dart';
import 'package:vertido/calculo/entradas.dart';
import 'package:vertido/guardado/almacen.dart';

void main() {
  late Directory carpeta;
  late Almacen a;
  Future<Almacen> abrir() =>
      Almacen.abrir(databaseFactoryFfi, '${carpeta.path}/v.db');

  setUp(() async {
    sqfliteFfiInit();
    carpeta = await Directory.systemTemp.createTemp();
    a = await abrir();
  });
  tearDown(() async {
    await a.cerrar();
    await carpeta.delete(recursive: true);
  });

  Registro registro(int dia, {int? id, String nota = ''}) => Registro(
    id: id,
    fecha: DateTime(2026, 12, dia),
    entradas: Entradas(gramos: 27),
    tiempos: [190, 201],
    calificacion: 4,
    resultado: Resultado.amargo,
    nota: nota,
  );

  test('todo sigue ahí tras cerrar y abrir', () async {
    await a.crearReceta('Domingo', Entradas(gramos: 30));
    await a.guardarRegistro(registro(1, nota: 'panela'));
    await a.recordar(Entradas(gramos: 18));
    await a.ponSonido(false);
    await a.cerrar();
    a = await abrir();
    final r = (await a.recetas()).single;
    expect((r.nombre, r.entradas.gramos), ('Domingo', 30));
    final h = (await a.historial()).single;
    expect(
      (h.nota, h.calificacion, h.resultado),
      ('panela', 4, Resultado.amargo),
    );
    expect(h.tiempos, [190, 201]);
    expect(h.fecha, DateTime(2026, 12));
    expect(h.entradas.gramos, 27);
    expect((await a.ultimas()).gramos, 18);
    expect(await a.sonido(), isFalse);
  });

  test('actualiza y borra solo la receta indicada', () async {
    final uno = await a.crearReceta('b', Entradas());
    final dos = await a.crearReceta('A', Entradas());
    expect([for (final r in await a.recetas()) r.nombre], ['A', 'b']);
    await a.actualizarReceta(
      Receta(id: uno.id, nombre: 'c', entradas: Entradas(ratio: 15)),
    );
    await a.borrarReceta(dos.id);
    final queda = (await a.recetas()).single;
    expect((queda.nombre, queda.entradas.ratio), ('c', 15));
  });

  test('historial del más reciente al más antiguo; borra uno', () async {
    await a.guardarRegistro(registro(1));
    await a.guardarRegistro(registro(3));
    await a.guardarRegistro(registro(2));
    final h = await a.historial();
    expect([for (final r in h) r.fecha.day], [3, 2, 1]);
    await a.borrarRegistro(h[1].id!);
    expect([for (final r in await a.historial()) r.fecha.day], [3, 1]);
  });

  test(
    'volver a guardar un registro borrado lo restaura sin duplicar',
    () async {
      await a.guardarRegistro(registro(1));
      final r = (await a.historial()).single;
      await a.guardarRegistro(r);
      expect(await a.historial(), hasLength(1));
    },
  );

  test('la primera vez usa valores por defecto y sonido', () async {
    expect((await a.ultimas()).toJson(), Entradas().toJson());
    expect(await a.sonido(), isTrue);
  });
}
