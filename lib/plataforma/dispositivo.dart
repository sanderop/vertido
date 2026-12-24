import '../temporizador/cronometro.dart';
import 'android.dart' if (dart.library.js_interop) 'web.dart' as plataforma;

/// Funciones del teléfono que Flutter no trae.
class Dispositivo {
  const Dispositivo();

  Future<void> pantallaActiva(bool activa) => plataforma.pantallaActiva(activa);

  Future<void> avisar(Aviso aviso, {required bool sonido}) =>
      plataforma.avisar(paso: aviso == Aviso.paso, sonido: sonido);
}
