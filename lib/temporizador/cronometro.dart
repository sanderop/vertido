import '../calculo/preparacion.dart';

/// Mide tiempo con el reloj del sistema, no contando pulsos: si la app
/// queda en segundo plano, al volver el tiempo sigue siendo correcto.
class Cronometro {
  Cronometro([this._ahora = DateTime.now]);

  final DateTime Function() _ahora;
  DateTime? _desde;
  Duration _previo = Duration.zero;

  bool get corriendo => _desde != null;

  Duration get transcurrido =>
      _desde == null ? _previo : _previo + _ahora().difference(_desde!);

  void iniciar() => _desde ??= _ahora();

  void pausar() {
    _previo = transcurrido;
    _desde = null;
  }

  void reiniciar() {
    _previo = Duration.zero;
    _desde = null;
  }
}

enum Aviso { prepara, paso }

/// Decide cuándo avisar. Cada aviso sale una sola vez, y los que
/// quedaron muy atrás (app en segundo plano) se descartan.
class Avisador {
  Avisador(List<Paso> pasos)
    : _avisos = [
        for (final p in pasos.skip(1)) ...[
          (en: Duration(seconds: p.inicio - 5), aviso: Aviso.prepara),
          (en: Duration(seconds: p.inicio), aviso: Aviso.paso),
        ],
      ];

  static const _vigencia = Duration(milliseconds: 1500);

  final List<({Duration en, Aviso aviso})> _avisos;
  int _siguiente = 0;

  Aviso? hasta(Duration t) {
    Aviso? pendiente;
    while (_siguiente < _avisos.length && _avisos[_siguiente].en <= t) {
      final a = _avisos[_siguiente++];
      if (t - a.en <= _vigencia) pendiente = a.aviso;
    }
    return pendiente;
  }

  void reiniciar() => _siguiente = 0;
}

/// Qué está pasando en un instante de la preparación.
class Momento {
  Momento(List<Paso> pasos, this.t) {
    final i = pasos.lastIndexWhere((p) => p.inicio * 1000 <= t.inMilliseconds);
    actual = pasos[i < 0 ? 0 : i];
    siguiente = i + 1 < pasos.length ? pasos[i + 1] : null;
  }

  final Duration t;
  late final Paso actual;
  late final Paso? siguiente;

  /// Segundos que faltan para el siguiente paso, redondeados hacia arriba.
  int get faltan => siguiente == null
      ? 0
      : ((siguiente!.inicio * 1000 - t.inMilliseconds) / 1000).ceil();

  /// Todavía cae agua en este paso. Es una estimación del ritmo de vertido.
  bool get vertiendo => actual.vierte && t.inMilliseconds < actual.fin * 1000;

  /// Gramos que debería marcar la báscula justo ahora.
  double get gramos {
    final previo = actual.acumulado - actual.agua;
    if (actual.duracion == 0) return actual.acumulado.toDouble();
    final avance = (t.inMilliseconds / 1000 - actual.inicio) / actual.duracion;
    return previo + actual.agua * avance.clamp(0.0, 1.0);
  }
}
