import 'dart:math';

import 'entradas.dart';
import 'metodos.dart';
import 'plan.dart';

/// Una acción de la preparación, en segundos desde el inicio.
class Paso {
  const Paso({
    required this.nombre,
    required this.inicio,
    required this.duracion,
    required this.agua,
    required this.acumulado,
  });

  final String nombre;
  final int inicio;

  /// Segundos que toma verter o actuar.
  final int duracion;

  /// Gramos que se vierten en este paso. Cero si no se vierte agua.
  final int agua;

  /// Lo que debe marcar la báscula al terminar.
  final int acumulado;

  bool get vierte => agua > 0;
  int get fin => inicio + duracion;
}

/// Lo que calcula la app a partir de las entradas.
/// Los pasos y las cantidades `PorTanda` son de una sola tanda.
class Preparacion {
  const Preparacion._({
    required this.cafe,
    required this.tandas,
    required this.aguaPorTanda,
    required this.camaPorTanda,
    required this.pasos,
    required this.finEstimado,
    required this.temperatura,
    required this.aviso,
  });

  factory Preparacion.calcular(Entradas e) {
    final tandas = e.tandas;
    final cafe = e.cafe / tandas;
    final cama = (cafe * e.ratioCama).round();
    final inmersion = e.metodo.inmersion;
    final pasos = inmersion == null
        ? _pasosCono(e, cafe, cama)
        : _pasosInmersion(inmersion, cama, e.plan);
    return Preparacion._(
      cafe: e.cafe,
      tandas: tandas,
      aguaPorTanda: (cafe * e.ratio).round(),
      camaPorTanda: cama,
      pasos: pasos,
      finEstimado:
          pasos.last.fin + (inmersion?.drenaje ?? _drenaje(pasos.last)),
      temperatura:
          e.tueste.temperatura +
          e.ajusteTemperatura -
          (e.molienda.masFinaQue(e.moliendaSugerida.$1) ? 2 : 0),
      aviso: _aviso(e),
    );
  }

  final double cafe;
  final int tandas;
  final int aguaPorTanda;
  final int camaPorTanda;
  final List<Paso> pasos;

  /// Segundo aproximado en que termina de drenar.
  final int finEstimado;
  final int temperatura;

  /// Advertencia sobre la molienda, si la hay.
  final String? aviso;

  double get cafePorTanda => cafe / tandas;
  int get aguaTotal => aguaPorTanda * tandas;
  int get bypassTotal => (aguaPorTanda - camaPorTanda) * tandas;
  int get enTaza => (aguaTotal - cafe * retencion).round();
}

/// Un vertido antes de repartir el agua: cuándo empieza y qué fracción
/// del agua de la cama debe haber caído al terminar.
typedef _Marca = ({String nombre, int inicio, double fraccion});

const _finBloom = 45;

List<Paso> _pasosCono(Entradas e, double cafe, int cama) {
  final marcas = _conPlan(
    e.vertido == TipoVertido.cuatroSeis
        ? _cuatroSeis(e.sabor, e.fuerza)
        : _conBloom(e.vertido, cafe, cama),
    e.plan,
  );
  final pasos = <Paso>[];
  var previo = 0;
  for (final (i, m) in marcas.indexed) {
    final acumulado = (cama * m.fraccion).round();
    final agua = acumulado - previo;
    final aRitmoNormal = (agua / 5).ceil();
    pasos.add(
      Paso(
        nombre: m.nombre,
        inicio: m.inicio,
        duracion: e.vertido == TipoVertido.unico && i > 0
            ? (agua / 4).ceil()
            : i + 1 < marcas.length
            ? min(aRitmoNormal, marcas[i + 1].inicio - m.inicio)
            : aRitmoNormal,
        agua: agua,
        acumulado: acumulado,
      ),
    );
    previo = acumulado;
  }
  return pasos;
}

/// Reemplaza tiempos y reparto por los de la persona, si corresponden.
List<_Marca> _conPlan(List<_Marca> sugeridas, Plan? plan) =>
    plan == null || plan.inicios.length != sugeridas.length
    ? sugeridas
    : [
        for (final (i, m) in sugeridas.indexed)
          (
            nombre: m.nombre,
            inicio: plan.inicios[i],
            fraccion: plan.fracciones[i],
          ),
      ];

List<_Marca> _conBloom(TipoVertido tipo, double cafe, int cama) {
  final intervalo = ((15 + cafe).clamp(30, 60) / 5).round() * 5;
  final (vertidos, espera, cada) = switch (tipo) {
    TipoVertido.unico => (1, _finBloom, 0),
    TipoVertido.pulsos => (6, _finBloom, 20),
    TipoVertido.bloomLargo => (2, 90, intervalo),
    _ => (3, _finBloom, intervalo),
  };
  final bloom = 2.5 * cafe / cama;
  return [
    (nombre: 'Bloom', inicio: 0, fraccion: bloom),
    for (var i = 1; i <= vertidos; i++)
      (
        nombre: vertidos == 1 ? 'Vertido continuo' : 'Vertido $i',
        inicio: espera + cada * (i - 1),
        fraccion: bloom + (1 - bloom) * i / vertidos,
      ),
  ];
}

List<_Marca> _cuatroSeis(Sabor sabor, Fuerza fuerza) => [
  (nombre: 'Sabor 1', inicio: 0, fraccion: 0.4 * sabor.primerVertido),
  (nombre: 'Sabor 2', inicio: 45, fraccion: 0.4),
  for (var i = 1; i <= fuerza.vertidos; i++)
    (
      nombre: 'Fuerza $i',
      inicio: 45 * (i + 1),
      fraccion: 0.4 + 0.6 * i / fuerza.vertidos,
    ),
];

List<Paso> _pasosInmersion(Inmersion i, int agua, Plan? plan) {
  final cierre = plan != null && plan.inicios.length == 2
      ? plan.inicios.last
      : i.espera;
  return [
    Paso(
      nombre: 'Toda el agua',
      inicio: 0,
      duracion: min((agua / 10).ceil(), cierre),
      agua: agua,
      acumulado: agua,
    ),
    Paso(
      nombre: i.cierre,
      inicio: cierre,
      duracion: 0,
      agua: 0,
      acumulado: agua,
    ),
  ];
}

/// Estimación: drena más lento cuanto más agua queda por pasar.
int _drenaje(Paso ultimo) => min(60, 20 + (ultimo.agua * 0.3).round());

String? _aviso(Entradas e) {
  final (minima, maxima) = e.moliendaSugerida;
  if (e.molienda.masFinaQue(minima)) {
    return e.metodo.esInmersion
        ? 'Tu molienda es más fina que la sugerida. '
              'Puede dejar sedimento y amargor.'
        : 'Tu molienda es más fina que la sugerida y puede atascar el filtro.';
  }
  if (maxima.masFinaQue(e.molienda)) {
    return 'Tu molienda es más gruesa que la sugerida. '
        'Puede quedar ácido o aguado.';
  }
  return null;
}
