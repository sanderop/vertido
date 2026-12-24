import 'package:flutter_test/flutter_test.dart';
import 'package:vertido/ajuste/ajuste.dart';
import 'package:vertido/calculo/entradas.dart';
import 'package:vertido/calculo/metodos.dart';

List<String> textos(Resultado r, Entradas e) => [
  for (final s in sugerir(r, e)) s.texto,
];

/// Campos que cambian entre dos entradas.
List<String> cambios(Entradas a, Entradas b) => [
  for (final k in a.toJson().keys)
    if (a.toJson()[k] != b.toJson()[k]) k,
];

void main() {
  test('si quedó bien no sugiere nada', () {
    expect(sugerir(Resultado.bien, Entradas()), isEmpty);
  });

  test('sigue el orden de la especificación', () {
    final e = Entradas();
    expect(textos(Resultado.amargo, e), [
      'Muele más grueso: media-gruesa',
      'Baja el agua 2 °C',
      'Menos vertidos: único continuo',
    ]);
    expect(textos(Resultado.acido, e), [
      'Muele más fino: media-fina',
      'Sube el agua 2 °C',
      'Más vertidos: pulsos cortos',
    ]);
    expect(textos(Resultado.aguado, e), [
      'Usa menos agua: ratio 1:15',
      'Muele más fino: media-fina',
    ]);
    expect(textos(Resultado.fuerte, e.copyWith(ratio: 16.5)), [
      'Usa más agua: ratio 1:17.5',
    ]);
    expect(textos(Resultado.atascado, e), [
      'Muele más grueso: media-gruesa',
      'Activa el bypass',
      'Usa un único vertido continuo',
    ]);
  });

  test('cada sugerencia cambia una sola cosa', () {
    final e = Entradas();
    for (final r in Resultado.values) {
      for (final s in sugerir(r, e)) {
        expect(cambios(e, s.entradas), hasLength(1), reason: s.texto);
      }
    }
    final amargo = sugerir(Resultado.amargo, e);
    expect(amargo[0].entradas.molienda, Molienda.mediaGruesa);
    expect(amargo[1].entradas.ajusteTemperatura, -2);
    expect(amargo[2].entradas.vertido, TipoVertido.unico);
  });

  test('con café ya molido no habla de moler', () {
    final e = Entradas(yaMolido: true);
    for (final r in Resultado.values) {
      expect(textos(r, e).join(), isNot(contains('Muele')));
    }
    expect(textos(Resultado.atascado, e).first, 'Activa el bypass');
  });

  test('en 4:6 cambia la fuerza', () {
    final e = Entradas(
      vertido: TipoVertido.cuatroSeis,
      fuerza: Fuerza.media,
      yaMolido: true,
    );
    expect(sugerir(Resultado.amargo, e).last.entradas.fuerza, Fuerza.suave);
    expect(sugerir(Resultado.acido, e).last.entradas.fuerza, Fuerza.fuerte);
    expect(
      textos(Resultado.acido, e).last,
      'Más vertidos: 4:6 con fuerza fuerte',
    );
    expect(textos(Resultado.acido, e.copyWith(fuerza: Fuerza.fuerte)), [
      'Sube el agua 2 °C',
    ]);
  });

  test('en los extremos no propone lo imposible', () {
    final fino = Entradas(
      molienda: Molienda.fina,
      ajusteTemperatura: 6,
      vertido: TipoVertido.pulsos,
      ratio: 10,
    );
    expect(sugerir(Resultado.acido, fino), isEmpty);
    expect(sugerir(Resultado.aguado, fino), isEmpty);
    final grueso = Entradas(
      molienda: Molienda.gruesa,
      vertido: TipoVertido.unico,
      usaBypass: true,
      ratio: 20,
    );
    expect(sugerir(Resultado.atascado, grueso), isEmpty);
    expect(sugerir(Resultado.fuerte, grueso), isEmpty);
  });

  test('el ratio puede llegar justo a sus límites', () {
    expect(
      sugerir(Resultado.aguado, Entradas(ratio: 11)).first.entradas.ratio,
      10,
    );
    expect(
      sugerir(Resultado.fuerte, Entradas(ratio: 19)).first.entradas.ratio,
      20,
    );
  });

  test('desde bloom largo se mueve como 3 vertidos', () {
    final e = Entradas(vertido: TipoVertido.bloomLargo);
    expect(
      sugerir(Resultado.acido, e).last.entradas.vertido,
      TipoVertido.pulsos,
    );
  });

  test('en inmersión no toca vertidos ni bypass', () {
    final e = Entradas(metodo: Metodo.clever, yaMolido: true);
    expect(sugerir(Resultado.atascado, e), isEmpty);
    expect(textos(Resultado.amargo, e), ['Baja el agua 2 °C']);
  });
}
