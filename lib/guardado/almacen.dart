import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';

import '../ajuste/ajuste.dart';
import '../calculo/entradas.dart';

class Receta {
  const Receta({
    required this.id,
    required this.nombre,
    required this.entradas,
  });
  final int id;
  final String nombre;
  final Entradas entradas;
}

/// Una preparación terminada.
class Registro {
  const Registro({
    this.id,
    required this.fecha,
    required this.entradas,
    required this.tiempos,
    required this.calificacion,
    required this.resultado,
    required this.nota,
  });

  /// Nulo mientras no se ha guardado.
  final int? id;
  final DateTime fecha;
  final Entradas entradas;

  /// Segundos hasta terminar de drenar, uno por tanda.
  final List<int> tiempos;

  /// De 1 a 5. Nulo si no se calificó.
  final int? calificacion;
  final Resultado? resultado;
  final String nota;
}

/// Todo lo que la app recuerda, en SQLite dentro del teléfono.
class Almacen {
  Almacen._(this._db);

  static Future<Almacen> abrir(DatabaseFactory fabrica, String ruta) async =>
      Almacen._(
        await fabrica.openDatabase(
          ruta,
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, _) async {
              await db.execute(
                'CREATE TABLE recetas('
                'id INTEGER PRIMARY KEY, nombre TEXT NOT NULL, '
                'entradas TEXT NOT NULL)',
              );
              await db.execute(
                'CREATE TABLE historial('
                'id INTEGER PRIMARY KEY, fecha INTEGER NOT NULL, '
                'entradas TEXT NOT NULL, tiempos TEXT NOT NULL, '
                'calificacion INTEGER, resultado TEXT, nota TEXT NOT NULL)',
              );
              await db.execute(
                'CREATE TABLE ajustes('
                'clave TEXT PRIMARY KEY, valor TEXT NOT NULL)',
              );
            },
          ),
        ),
      );

  final Database _db;

  Future<void> cerrar() => _db.close();

  Future<List<Receta>> recetas() async => [
    for (final f in await _db.query(
      'recetas',
      orderBy: 'nombre COLLATE NOCASE',
    ))
      Receta(
        id: f['id']! as int,
        nombre: f['nombre']! as String,
        entradas: _entradas(f['entradas']),
      ),
  ];

  Future<Receta> crearReceta(String nombre, Entradas e) async => Receta(
    id: await _db.insert('recetas', {
      'nombre': nombre,
      'entradas': jsonEncode(e.toJson()),
    }),
    nombre: nombre,
    entradas: e,
  );

  Future<void> actualizarReceta(Receta r) => _db.update(
    'recetas',
    {'nombre': r.nombre, 'entradas': jsonEncode(r.entradas.toJson())},
    where: 'id = ?',
    whereArgs: [r.id],
  );

  Future<void> borrarReceta(int id) =>
      _db.delete('recetas', where: 'id = ?', whereArgs: [id]);

  /// Del más reciente al más antiguo.
  Future<List<Registro>> historial() async => [
    for (final f in await _db.query(
      'historial',
      orderBy: 'fecha DESC, id DESC',
    ))
      Registro(
        id: f['id']! as int,
        fecha: DateTime.fromMillisecondsSinceEpoch(f['fecha']! as int),
        entradas: _entradas(f['entradas']),
        tiempos: (jsonDecode(f['tiempos']! as String) as List).cast<int>(),
        calificacion: f['calificacion'] as int?,
        resultado: Resultado.values
            .where((r) => r.name == f['resultado'])
            .firstOrNull,
        nota: f['nota']! as String,
      ),
  ];

  Future<void> guardarRegistro(Registro r) => _db.insert('historial', {
    'id': r.id,
    'fecha': r.fecha.millisecondsSinceEpoch,
    'entradas': jsonEncode(r.entradas.toJson()),
    'tiempos': jsonEncode(r.tiempos),
    'calificacion': r.calificacion,
    'resultado': r.resultado?.name,
    'nota': r.nota,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> borrarRegistro(int id) =>
      _db.delete('historial', where: 'id = ?', whereArgs: [id]);

  /// Última configuración usada, para no repetirla cada mañana.
  Future<Entradas> ultimas() async => _entradas(await _ajuste('ultimas'));
  Future<void> recordar(Entradas e) =>
      _ponAjuste('ultimas', jsonEncode(e.toJson()));

  Future<bool> sonido() async => await _ajuste('sonido') != 'no';
  Future<void> ponSonido(bool activo) =>
      _ponAjuste('sonido', activo ? 'si' : 'no');

  Future<String?> _ajuste(String clave) async =>
      (await _db.query(
            'ajustes',
            where: 'clave = ?',
            whereArgs: [clave],
          )).firstOrNull?['valor']
          as String?;

  Future<void> _ponAjuste(String clave, String valor) => _db.insert('ajustes', {
    'clave': clave,
    'valor': valor,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  static Entradas _entradas(Object? texto) => texto == null
      ? Entradas()
      : Entradas.fromJson(jsonDecode(texto as String) as Map<String, Object?>);
}
