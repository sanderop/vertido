import 'dart:math';

import '../calculo/entradas.dart';
import '../calculo/plan.dart';
import '../calculo/preparacion.dart';

/// Cambia el inicio del paso [i]. Los siguientes se corren lo mismo,
/// para conservar la separación entre vertidos.
Entradas moverInicio(Entradas e, int i, int segundo) {
  final pasos = Preparacion.calcular(e).pasos;
  final (minimo, maximo) = limitesInicio(pasos, i);
  final corrimiento = segundo.clamp(minimo, maximo) - pasos[i].inicio;
  return _aplicar(
    e,
    [for (final (k, p) in pasos.indexed) p.inicio + (k >= i ? corrimiento : 0)],
    [for (final p in pasos) p.acumulado],
  );
}

/// Cambia lo que debe marcar la báscula al terminar el paso [i].
Entradas cambiarAcumulado(Entradas e, int i, int gramos) {
  final pasos = Preparacion.calcular(e).pasos;
  final (minimo, maximo) = limitesAcumulado(pasos, i);
  return _aplicar(
    e,
    [for (final p in pasos) p.inicio],
    [
      for (final (k, p) in pasos.indexed)
        k == i ? gramos.clamp(minimo, maximo) : p.acumulado,
    ],
  );
}

(int, int) limitesInicio(List<Paso> pasos, int i) => (
  pasos[i - 1].inicio + Plan.separacion,
  Plan.inicioMax - (pasos.last.inicio - pasos[i].inicio),
);

/// Cada vertido conserva al menos el 2 % del agua, para que no
/// desaparezca al reducir la dosis.
(int, int) limitesAcumulado(List<Paso> pasos, int i) {
  final hueco = (pasos.last.acumulado * 0.02).ceil();
  final minimo = (i == 0 ? 0 : pasos[i - 1].acumulado) + hueco;
  return (minimo, max(minimo, pasos[i + 1].acumulado - hueco));
}

Entradas _aplicar(Entradas e, List<int> inicios, List<int> acumulados) {
  final plan = Plan.validar(inicios, [
    for (final a in acumulados) a / acumulados.last,
  ]);
  return plan == null ? e : e.conPlan(plan);
}
