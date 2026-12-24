import 'package:flutter_test/flutter_test.dart';
import 'package:vertido/calculadora/edicion.dart';
import 'package:vertido/calculo/entradas.dart';
import 'package:vertido/calculo/metodos.dart';
import 'package:vertido/calculo/plan.dart';
import 'package:vertido/calculo/preparacion.dart';
import 'package:vertido/comun/formato.dart';

List<Paso> pasos(Entradas e) => Preparacion.calcular(e).pasos;
List<int> inicios(Entradas e) => [for (final p in pasos(e)) p.inicio];
List<int> metas(Entradas e) => [for (final p in pasos(e)) p.acumulado];

void main() {
  final base = Entradas(gramos: 30); // 0/45/90/135 s, 75/210/345/480 g

  test('mover un paso corre los siguientes y no toca el agua', () {
    final e = moverInicio(base, 1, 60);
    expect(inicios(e), [0, 60, 105, 150]);
    expect(metas(e), metas(base));
    expect(inicios(moverInicio(e, 3, 200)), [0, 60, 105, 200]);
  });

  test('cambiar la báscula solo cambia ese paso', () {
    final e = cambiarAcumulado(base, 0, 90);
    expect(metas(e), [90, 210, 345, 480]);
    expect(pasos(e)[1].agua, 120);
    expect(inicios(e), inicios(base));
  });

  test('no deja pasos imposibles', () {
    expect(inicios(moverInicio(base, 1, 0)), [0, 10, 55, 100]);
    expect(inicios(moverInicio(base, 1, 9999)), [0, 810, 855, 900]);
    expect(metas(cambiarAcumulado(base, 1, 9999)), [75, 335, 345, 480]);
    expect(metas(cambiarAcumulado(base, 0, -5)), [10, 210, 345, 480]);
  });

  test('al cambiar la dosis se conservan tiempos y proporciones', () {
    final e = moverInicio(cambiarAcumulado(base, 0, 96), 1, 60);
    final chica = e.copyWith(gramos: 15);
    expect(inicios(chica), [0, 60, 105, 150]);
    expect(metas(chica), [48, 105, 173, 240]);
    expect(chica.copyWith(usaBypass: true).plan, isNotNull);
  });

  test('otra secuencia de pasos vuelve a lo sugerido', () {
    final e = moverInicio(base, 1, 60);
    expect(e.copyWith(vertido: TipoVertido.pulsos).plan, isNull);
    expect(e.copyWith(metodo: Metodo.clever).plan, isNull);
    expect(e.copyWith(sabor: Sabor.dulce).plan, isNull);
    expect(e.copyWith(fuerza: Fuerza.suave).plan, isNull);
    expect(e.copyWith(metodo: Metodo.kalita185).plan, isNotNull);
    expect(inicios(e.conPlan(null)), inicios(base));
  });

  test('en inmersión se cambia la espera', () {
    final e = moverInicio(Entradas(metodo: Metodo.clever), 1, 150);
    expect(inicios(e), [0, 150]);
    expect(metas(e), [320, 320]);
    final corta = moverInicio(e, 1, 10);
    expect(pasos(corta).first.duracion, 10);
    expect(e.copyWith(metodo: Metodo.prensa).plan, isNull);
  });

  test('un plan guardado imposible se descarta', () {
    expect(Plan.validar([0, 45], [0.2, 1]), isNotNull);
    expect(Plan.validar([0], [1]), isNull);
    expect(Plan.validar([5, 45], [0.2, 1]), isNull);
    expect(Plan.validar([0, 9], [0.2, 1]), isNull);
    expect(Plan.validar([0, 901], [0.2, 1]), isNull);
    expect(Plan.validar([0, 45], [0.2, 0.9]), isNull);
    expect(Plan.validar([0, 45], [0, 1]), isNull);
    expect(Plan.validar([0, 45, 90], [0.5, 0.4, 1]), isNull);
    expect(Plan.validar([0, 45], [1]), isNull);
    expect(Plan.fromJson('x'), isNull);
    expect(Plan.fromJson({'inicios': 1}), isNull);
    expect(
      Plan.fromJson({
        'inicios': [0, 'a'],
        'fracciones': [0.5, 1],
      }),
      isNull,
    );
    // De otra cantidad de pasos: manda lo sugerido.
    final e = base.conPlan(Plan.validar([0, 45], [0.2, 1]));
    expect(metas(e), metas(base));
  });

  test('ninguna edición extrema deja vertidos vacíos ni se pierde', () {
    for (final v in TipoVertido.values) {
      for (final desde in [5.0, 13.0, 36.0]) {
        var e = Entradas(gramos: desde, vertido: v);
        final n = pasos(e).length;
        for (var i = 0; i < n - 1; i++) {
          e = cambiarAcumulado(e, i, i.isEven ? 0 : 9999);
          e = moverInicio(e, i + 1, 0);
        }
        for (final a in [5.0, 7.5, 20.0, 36.0]) {
          for (final ratio in [10.0, 13.5, 20.0]) {
            for (final bypass in [false, true]) {
              var otra = e
                  .copyWith(gramos: a, usaBypass: bypass)
                  .copyWith(ratio: ratio);
              for (var i = 0; i < n - 1; i++) {
                otra = cambiarAcumulado(otra, i, pasos(otra)[i].acumulado);
              }
              expect(otra.plan, isNotNull);
              expect(pasos(otra).every((p) => p.vierte), isTrue);
              expect(
                pasos(otra).last.acumulado,
                Preparacion.calcular(otra).camaPorTanda,
              );
            }
          }
        }
      }
    }
  });

  test('lee tiempos escritos', () {
    expect(leerReloj('1:35'), 95);
    expect(leerReloj('95'), 95);
    expect(leerReloj('1.5'), isNull);
    expect(leerReloj(':'), isNull);
  });
}
