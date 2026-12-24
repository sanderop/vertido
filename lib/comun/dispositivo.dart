import 'package:flutter/services.dart';

import '../temporizador/cronometro.dart';

/// Funciones del teléfono: ver `MainActivity.kt`.
class Dispositivo {
  const Dispositivo();

  static const _canal = MethodChannel('vertido/dispositivo');

  Future<void> pantallaActiva(bool activa) =>
      _canal.invokeMethod('pantallaActiva', activa);

  Future<void> avisar(Aviso aviso, {required bool sonido}) => _canal
      .invokeMethod('avisar', {'paso': aviso == Aviso.paso, 'sonido': sonido});
}
