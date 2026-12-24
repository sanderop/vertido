import 'package:flutter_test/flutter_test.dart';
import 'package:vertido/calculo/entradas.dart';
import 'package:vertido/calculo/metodos.dart';
import 'package:vertido/calculo/preparacion.dart';

Preparacion calc(Entradas e) => Preparacion.calcular(e);
List<int> acumulados(Entradas e) => [
  for (final p in calc(e).pasos) p.acumulado,
];
List<int> inicios(Entradas e) => [for (final p in calc(e).pasos) p.inicio];

void main() {
  group('casos de referencia', () {
    test('30 g a 1:16 en 3 vertidos', () {
      final e = Entradas(gramos: 30);
      expect(acumulados(e), [75, 210, 345, 480]);
      expect(inicios(e), [0, 45, 90, 135]);
      expect(calc(e).enTaza, 420);
      expect(calc(e).finEstimado, 222);
    });
    test('30 g a 1:16 con bypass', () {
      final e = Entradas(gramos: 30, usaBypass: true);
      expect(acumulados(e), [75, 190, 305, 420]);
      expect(calc(e).bypassTotal, 60);
      expect(calc(e).aguaTotal, 480);
    });
    test('20 g a 1:16 en 4:6 neutro fuerte', () {
      final e = Entradas(vertido: TipoVertido.cuatroSeis);
      expect(acumulados(e), [64, 128, 192, 256, 320]);
      expect(inicios(e), [0, 45, 90, 135, 180]);
    });
    test('18 g a 1:16.5 en 4:6 dulce fuerte', () {
      final e = Entradas(
        gramos: 18,
        ratio: 16.5,
        vertido: TipoVertido.cuatroSeis,
        sabor: Sabor.dulce,
      );
      expect(acumulados(e), [48, 119, 178, 238, 297]);
    });
    test('5 tazas de 125 ml a 1:16', () {
      final p = calc(Entradas(porTazas: true, tazas: 5, mlPorTaza: 125));
      expect((p.cafe, p.aguaTotal), (45, 720));
    });
    test('5 tazas de 150 ml a 1:16.5 se dividen en dos tandas', () {
      final p = calc(Entradas(porTazas: true, tazas: 5, ratio: 16.5));
      expect((p.cafe, p.aguaTotal), (52, 858));
      expect((p.tandas, p.cafePorTanda), (2, 26));
    });
  });

  group('otros vertidos', () {
    test('único continuo va a unos 4 g/s', () {
      final p = calc(Entradas(vertido: TipoVertido.unico)).pasos;
      expect([for (final x in p) x.acumulado], [50, 320]);
      expect((p.last.inicio, p.last.duracion), (45, 68));
    });
    test('pulsos: bloom y seis iguales cada 20 s', () {
      final e = Entradas(vertido: TipoVertido.pulsos);
      expect(inicios(e), [0, 45, 65, 85, 105, 125, 145]);
      expect(acumulados(e), [50, 95, 140, 185, 230, 275, 320]);
    });
    test('bloom largo espera 90 s', () {
      final e = Entradas(vertido: TipoVertido.bloomLargo);
      expect(inicios(e), [0, 90, 125]);
      expect(acumulados(e), [50, 185, 320]);
    });
    test('la fuerza del 4:6 cambia los vertidos finales', () {
      final e = Entradas(vertido: TipoVertido.cuatroSeis);
      expect(acumulados(e.copyWith(fuerza: Fuerza.suave)), [64, 128, 320]);
      expect(acumulados(e.copyWith(fuerza: Fuerza.media)), [64, 128, 224, 320]);
      expect(acumulados(e.copyWith(sabor: Sabor.acido)).first, 77);
    });
    test('el intervalo crece con la dosis, entre 30 y 60 s', () {
      expect(inicios(Entradas(gramos: 10)), [0, 45, 75, 105]);
      expect(inicios(Entradas(gramos: 20)), [0, 45, 80, 115]);
      expect(inicios(Entradas(gramos: 50, metodo: Metodo.chemex)), [
        0,
        45,
        105,
        165,
      ]);
    });
  });

  group('duración y drenaje', () {
    List<int> duraciones(Entradas e) => [
      for (final p in calc(e).pasos) p.duracion,
    ];
    test('se vierte a unos 5 g/s y el drenaje depende del último vertido', () {
      expect(duraciones(Entradas(gramos: 30)), [15, 27, 27, 27]);
      // Último vertido de 45 g: 145 + 9 + 20 + 14 s.
      expect(calc(Entradas(vertido: TipoVertido.pulsos)).finEstimado, 188);
      // Con mucha agua el drenaje se topa en 60 s.
      expect(calc(Entradas(vertido: TipoVertido.unico)).finEstimado, 173);
    });
    test('un vertido grande termina antes del siguiente', () {
      final e = Entradas(gramos: 36, ratio: 20, vertido: TipoVertido.pulsos);
      expect(duraciones(e)[1], 20);
    });
    test('los pasos tienen nombre propio', () {
      List<String> nombres(TipoVertido v) => [
        for (final p in calc(Entradas(vertido: v)).pasos) p.nombre,
      ];
      expect(nombres(TipoVertido.unico), ['Bloom', 'Vertido continuo']);
      expect(nombres(TipoVertido.tres), [
        'Bloom',
        'Vertido 1',
        'Vertido 2',
        'Vertido 3',
      ]);
    });
    test('en inmersión se vierte todo a unos 10 g/s', () {
      final p = calc(Entradas(gramos: 50, metodo: Metodo.prensa)).pasos;
      expect((p.first.duracion, p.last.duracion), (80, 0));
    });
  });

  group('inmersión', () {
    test('prensa: toda el agua y émbolo a los 4 minutos', () {
      final p = calc(Entradas(gramos: 50, metodo: Metodo.prensa));
      expect([for (final x in p.pasos) x.inicio], [0, 240]);
      expect([for (final x in p.pasos) x.agua], [800, 0]);
      expect(p.pasos.last.nombre, 'Baja el émbolo');
      expect(p.pasos.last.vierte, isFalse);
      expect(p.finEstimado, 260);
    });
    test('ignora el bypass y el tipo de vertido', () {
      final p = calc(
        Entradas(
          metodo: Metodo.clever,
          usaBypass: true,
          vertido: TipoVertido.pulsos,
        ),
      );
      expect((p.pasos.length, p.bypassTotal), (2, 0));
    });
    test('divide en tandas si el agua rebosa aunque la dosis quepa', () {
      final e = Entradas(gramos: 15, metodo: Metodo.switch02);
      expect(calc(e).tandas, 1);
      expect(calc(e.copyWith(ratio: 16.5)).tandas, 2);
    });
  });

  group('temperatura y avisos', () {
    test('depende del tueste', () {
      expect(calc(Entradas(tueste: Tueste.claro)).temperatura, 94);
      expect(calc(Entradas()).temperatura, 92);
      expect(calc(Entradas(tueste: Tueste.oscuro)).temperatura, 87);
    });
    test('baja 2 grados y avisa si la molienda es más fina', () {
      final p = calc(Entradas(molienda: Molienda.fina));
      expect(p.temperatura, 90);
      expect(p.aviso, contains('atascar'));
    });
    test('la molienda dentro del rango no avisa', () {
      expect(calc(Entradas(molienda: Molienda.mediaFina)).aviso, isNull);
      expect(calc(Entradas()).aviso, isNull);
    });
    test('avisa si es más gruesa, sin tocar la temperatura', () {
      final p = calc(Entradas(molienda: Molienda.gruesa));
      expect(p.temperatura, 92);
      expect(p.aviso, contains('más gruesa'));
    });
    test('el 4:6 pide media-gruesa', () {
      final p = calc(Entradas(vertido: TipoVertido.cuatroSeis));
      expect(p.aviso, contains('atascar'));
    });
    test('en inmersión habla de sedimento', () {
      expect(
        calc(Entradas(metodo: Metodo.prensa)).aviso,
        contains('sedimento'),
      );
    });
    test('suma el ajuste manual', () {
      expect(calc(Entradas(ajusteTemperatura: 2)).temperatura, 94);
    });
  });

  test('en toda combinación el agua cuadra y los tiempos avanzan', () {
    var casos = 0;
    for (final metodo in Metodo.values) {
      for (final vertido in TipoVertido.values) {
        for (final bypass in [false, true]) {
          for (final fuerza in Fuerza.values) {
            for (var ratio = 10.0; ratio <= 20; ratio += 0.5) {
              for (final g in [5.0, 12.5, 20.5, 36.0, 47.0, 101.5]) {
                final e = Entradas(
                  gramos: g,
                  ratio: ratio,
                  metodo: metodo,
                  vertido: vertido,
                  fuerza: fuerza,
                  usaBypass: bypass,
                );
                final p = calc(e);
                expect(
                  p.pasos.last.acumulado * p.tandas + p.bypassTotal,
                  p.aguaTotal,
                );
                expect(p.aguaTotal, closeTo(g * ratio, p.tandas / 2 + 1e-6));
                expect(p.cafePorTanda, lessThanOrEqualTo(metodo.dosisMax));
                expect(p.pasos.fold(0, (s, x) => s + x.agua), p.camaPorTanda);
                for (var i = 1; i < p.pasos.length; i++) {
                  expect(
                    p.pasos[i].inicio,
                    greaterThanOrEqualTo(p.pasos[i - 1].fin),
                    reason: '$metodo $vertido $g $ratio',
                  );
                }
                expect(p.finEstimado, greaterThan(p.pasos.last.fin));
                casos++;
              }
            }
          }
        }
      }
    }
    expect(casos, greaterThan(30000));
  });
}
