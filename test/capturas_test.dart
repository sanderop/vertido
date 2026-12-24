@Tags(['capturas'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vertido/ajuste/ajuste.dart';
import 'package:vertido/calculo/entradas.dart';
import 'package:vertido/calculo/metodos.dart';
import 'package:vertido/guardado/almacen.dart';

import 'apoyo.dart';

/// Imágenes de referencia. Actualizar: `flutter test --update-goldens`.
void main() {
  setUpAll(cargarFuentes);

  Future<void> foto(WidgetTester t, String nombre) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('capturas/$nombre.png'),
  );

  Future<Mundo> abrir(WidgetTester t, [Entradas? e]) async {
    final m = await abrirApp(
      t,
      entradas: e ?? Entradas(gramos: 30),
      antes: (a) async {
        await a.crearReceta('Domingo, 5 tazas', Entradas(gramos: 45));
        await a.crearReceta(
          'Dulce entre semana',
          Entradas(gramos: 18, ratio: 16.5, vertido: TipoVertido.cuatroSeis),
        );
        await a.guardarRegistro(
          Registro(
            fecha: DateTime(2026, 12, 20, 11, 9),
            entradas: Entradas(gramos: 20),
            tiempos: const [198],
            calificacion: 4,
            resultado: Resultado.aguado,
            nota: 'Ejemplo de nota: panela y naranja.',
          ),
        );
      },
    );
    t.view.physicalSize = const Size(824, 1784);
    t.view.devicePixelRatio = 2;
    await t.pumpAndSettle();
    return m;
  }

  testWidgets('calculadora', (t) async {
    await abrir(t);
    await foto(t, 'calculadora');
    await t.drag(find.byType(ListView).first, const Offset(0, -900));
    await t.pumpAndSettle();
    await foto(t, 'calculadora_abajo');
  });

  testWidgets('tazas y 4:6 con molienda fina', (t) async {
    await abrir(
      t,
      Entradas(
        porTazas: true,
        tazas: 5,
        mlPorTaza: 125,
        molienda: Molienda.fina,
        vertido: TipoVertido.cuatroSeis,
      ),
    );
    await foto(t, 'tazas');
  });

  testWidgets('temporizador y registro', (t) async {
    final m = await abrir(t, Entradas(gramos: 30, usaBypass: true));
    await t.tap(find.widgetWithText(FilledButton, 'Preparar'));
    await t.pumpAndSettle();
    await foto(t, 'listo');
    await t.tap(find.text('Empezar'));
    await avanzar(t, m, 104);
    await foto(t, 'temporizador');
    await avanzar(t, m, 100);
    await foto(t, 'temporizador_final');
    await t.tap(find.text('Ya drenó'));
    await t.pumpAndSettle();
    await t.tap(find.text('Aguado'));
    await t.pumpAndSettle();
    await foto(t, 'registro');
  });

  testWidgets('recetas, historial y opciones', (t) async {
    await abrir(t);
    await t.tap(find.text('Recetas'));
    await t.pumpAndSettle();
    await foto(t, 'recetas');
    await t.tap(find.text('Historial'));
    await t.pumpAndSettle();
    await foto(t, 'historial');
    await t.tap(find.text('Preparar').last);
    await t.pumpAndSettle();
    await t.tap(find.text('3 vertidos'));
    await t.pumpAndSettle();
    await foto(t, 'opciones');
  });

  testWidgets('editar vertidos', (t) async {
    await abrir(t);
    await t.tap(find.text('Editar'));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.add).at(1));
    await t.tap(find.byIcon(Icons.add).first);
    await t.pumpAndSettle();
    await foto(t, 'editar');
    await t.tap(find.text('Listo'));
    await t.pumpAndSettle();
    await foto(t, 'calculadora_editada');
  });

  testWidgets('modo oscuro', (t) async {
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final m = await abrir(t);
    await foto(t, 'oscuro');
    await t.tap(find.widgetWithText(FilledButton, 'Preparar'));
    await t.pumpAndSettle();
    await t.tap(find.text('Empezar'));
    await avanzar(t, m, 60);
    await foto(t, 'oscuro_temporizador');
  });
}
