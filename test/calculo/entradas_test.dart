import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vertido/calculo/entradas.dart';
import 'package:vertido/calculo/metodos.dart';
import 'package:vertido/calculo/plan.dart';

void main() {
  test('nunca sale de los límites', () {
    final bajo = Entradas(
      gramos: -3,
      ratio: 1,
      tazas: 0,
      mlPorTaza: 1,
      ajusteTemperatura: -90,
    );
    expect((bajo.gramos, bajo.ratio, bajo.tazas), (5, 10, 1));
    expect((bajo.mlPorTaza, bajo.ajusteTemperatura), (50, -6));
    final alto = Entradas(
      gramos: 9999,
      ratio: 99,
      tazas: 99,
      mlPorTaza: 9999,
      ajusteTemperatura: 90,
    );
    expect((alto.gramos, alto.ratio, alto.tazas), (150, 20, 12));
    expect((alto.mlPorTaza, alto.ajusteTemperatura), (500, 6));
    expect(Entradas(gramos: 18.3).gramos, 18.5);
  });

  test('ratio de cama: sugerido, elegido y acotado', () {
    final e = Entradas(usaBypass: true);
    expect(e.ratioCama, 14);
    expect(e.copyWith(ratioCama: 12).ratioCama, 12);
    expect(e.copyWith(ratioCama: 30).ratioCama, 15.5);
    expect(e.copyWith(ratio: 11).ratioCama, 10);
    expect(e.copyWith(usaBypass: false).ratioCama, 16);
  });

  test('cambiar el ratio final devuelve la cama a su valor sugerido', () {
    final e = Entradas(usaBypass: true, ratioCama: 12);
    expect(e.copyWith(ratio: 17).ratioCama, 15);
    expect(e.copyWith(gramos: 25).ratioCama, 12);
  });

  test('a 1:10 no cabe bypass', () {
    final e = Entradas(ratio: 10, usaBypass: true);
    expect((e.puedeBypass, e.bypassActivo, e.ratioCama), (false, false, 10));
  });

  test('sobrevive a guardarse y leerse', () {
    final e = Entradas(
      porTazas: true,
      gramos: 27,
      tazas: 5,
      mlPorTaza: 125,
      ratio: 16.5,
      metodo: Metodo.origamiM,
      molienda: Molienda.gruesa,
      yaMolido: true,
      tueste: Tueste.oscuro,
      ajusteTemperatura: -2,
      vertido: TipoVertido.cuatroSeis,
      sabor: Sabor.dulce,
      fuerza: Fuerza.media,
      usaBypass: true,
      ratioCama: 13,
      plan: Plan.validar([0, 50, 100, 150], [0.2, 0.4, 0.7, 1]),
    );
    final leido = Entradas.fromJson(
      jsonDecode(jsonEncode(e.toJson())) as Map<String, Object?>,
    );
    expect(leido.toJson(), e.toJson());
    // Todos los campos difieren del valor por defecto: ninguno se pierde.
    final base = Entradas().toJson();
    for (final k in base.keys) {
      expect(leido.toJson()[k], isNot(base[k]), reason: k);
    }
  });

  test('los datos dañados vuelven al valor por defecto', () {
    final e = Entradas.fromJson({
      'gramos': 'x',
      'ratio': double.nan,
      'metodo': 'sifon',
      'tazas': null,
    });
    expect(e.toJson(), Entradas().toJson());
  });
}
