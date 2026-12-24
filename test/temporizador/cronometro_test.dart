import 'package:flutter_test/flutter_test.dart';
import 'package:vertido/calculo/entradas.dart';
import 'package:vertido/calculo/metodos.dart';
import 'package:vertido/calculo/preparacion.dart';
import 'package:vertido/temporizador/cronometro.dart';

Duration s(num x) => Duration(milliseconds: (x * 1000).round());

void main() {
  final pasos = Preparacion.calcular(Entradas(gramos: 30)).pasos;

  test('cuenta, pausa, reanuda y reinicia', () {
    var ahora = DateTime(2026);
    final c = Cronometro(() => ahora);
    expect((c.corriendo, c.transcurrido), (false, Duration.zero));
    c.iniciar();
    ahora = ahora.add(s(10));
    c.iniciar(); // repetir no reinicia
    expect(c.transcurrido, s(10));
    c.pausar();
    ahora = ahora.add(s(60));
    expect((c.corriendo, c.transcurrido), (false, s(10)));
    c.iniciar();
    ahora = ahora.add(s(5));
    expect(c.transcurrido, s(15));
    c.reiniciar();
    expect((c.corriendo, c.transcurrido), (false, Duration.zero));
  });

  test('avisa 5 s antes y al empezar cada paso, una sola vez', () {
    final a = Avisador(pasos);
    final vistos = <(double, Aviso)>[];
    for (var t = 0.0; t < 200; t += 0.1) {
      final aviso = a.hasta(s(t));
      if (aviso != null) vistos.add((t.roundToDouble(), aviso));
    }
    expect(vistos, [
      (40, Aviso.prepara),
      (45, Aviso.paso),
      (85, Aviso.prepara),
      (90, Aviso.paso),
      (130, Aviso.prepara),
      (135, Aviso.paso),
    ]);
  });

  test('al volver tarde no suelta avisos viejos', () {
    final a = Avisador(pasos);
    expect(a.hasta(s(100)), isNull);
    expect(a.hasta(s(130.1)), Aviso.prepara);
    a.reiniciar();
    expect(a.hasta(s(45)), Aviso.paso);
  });

  test('momento: paso actual, siguiente y cuenta regresiva', () {
    final m = Momento(pasos, s(50.2));
    expect((m.actual.acumulado, m.siguiente!.acumulado), (210, 345));
    expect(m.faltan, 40);
    final ultimo = Momento(pasos, s(300));
    expect((ultimo.siguiente, ultimo.faltan, ultimo.gramos), (null, 0, 480));
  });

  test('los gramos suben durante el vertido y luego esperan', () {
    expect(Momento(pasos, Duration.zero).gramos, 0);
    expect(Momento(pasos, s(7.5)).gramos, 37.5);
    expect(Momento(pasos, s(30)).gramos, 75);
    expect(Momento(pasos, s(58.5)).gramos, 142.5);
    expect(Momento(pasos, s(14.9)).vertiendo, isTrue);
    expect(Momento(pasos, s(15)).vertiendo, isFalse);
    final prensa = Preparacion.calcular(
      Entradas(gramos: 50, metodo: Metodo.prensa),
    ).pasos;
    expect(Momento(prensa, s(250)).gramos, 800);
  });
}
