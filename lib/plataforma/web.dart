import 'dart:js_interop';

import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Lado Dart de `web/dispositivo.js`.
@JS('vertido.pantallaActiva')
external void _pantallaActiva(bool activa);

@JS('vertido.avisar')
external void _avisar(bool paso, bool sonido);

/// SQLite guardado en el navegador. Sin worker: Safari no siempre lo permite.
DatabaseFactory get fabricaDatos => databaseFactoryFfiWebNoWebWorker;

Future<void> pantallaActiva(bool activa) async => _pantallaActiva(activa);

Future<void> avisar({required bool paso, required bool sonido}) async =>
    _avisar(paso, sonido);
