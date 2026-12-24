import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

/// Lado Dart de `MainActivity.kt`.
const _canal = MethodChannel('vertido/dispositivo');

sqflite.DatabaseFactory get fabricaDatos => sqflite.databaseFactory;

Future<void> pantallaActiva(bool activa) =>
    _canal.invokeMethod('pantallaActiva', activa);

Future<void> avisar({required bool paso, required bool sonido}) =>
    _canal.invokeMethod('avisar', {'paso': paso, 'sonido': sonido});
