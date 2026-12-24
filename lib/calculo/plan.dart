/// Tiempos y reparto de agua elegidos por la persona, en lugar de los
/// sugeridos. El agua va en fracciones: al cambiar la dosis, se escala.
class Plan {
  const Plan._(this.inicios, this.fracciones);

  static const separacion = 10;
  static const inicioMax = 900;

  /// Nulo si los datos no forman una preparación posible.
  static Plan? validar(List<int> inicios, List<double> fracciones) {
    final n = inicios.length;
    if (n < 2 || fracciones.length != n) return null;
    if (inicios.first != 0 || inicios.last > inicioMax) return null;
    if (fracciones.first < 0.01 || fracciones.last != 1) return null;
    for (var i = 1; i < n; i++) {
      if (inicios[i] - inicios[i - 1] < separacion) return null;
      // En inmersión el segundo paso no vierte: ambos valen 1.
      final sinAgua = n == 2 && fracciones.first == 1;
      if (!sinAgua && fracciones[i] - fracciones[i - 1] < 0.01) return null;
    }
    return Plan._(List.unmodifiable(inicios), List.unmodifiable(fracciones));
  }

  static Plan? fromJson(Object? j) {
    if (j is! Map) return null;
    final inicios = j['inicios'], fracciones = j['fracciones'];
    if (inicios is! List || fracciones is! List) return null;
    if (![...inicios, ...fracciones].every((x) => x is num && x.isFinite)) {
      return null;
    }
    return validar(
      [for (final x in inicios) (x as num).toInt()],
      [for (final x in fracciones) (x as num).toDouble()],
    );
  }

  /// Segundo en que empieza cada paso.
  final List<int> inicios;

  /// Parte del agua de la cama que debe haber caído al terminar cada paso.
  final List<double> fracciones;

  Map<String, Object?> toJson() => {
    'inicios': inicios,
    'fracciones': fracciones,
  };
}
