import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vertido/ajuste/ajuste.dart';
import 'package:vertido/calculo/entradas.dart';
import 'package:vertido/calculo/metodos.dart';
import 'package:vertido/guardado/almacen.dart';
import 'package:vertido/temporizador/cronometro.dart';

import 'apoyo.dart';

Future<void> tocar(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> tocarTexto(WidgetTester t, String s) => tocar(t, find.text(s));

Finder icono(String nombre) =>
    find.byWidgetPredicate((w) => w is Icon && w.semanticLabel == nombre);

void main() {
  setUpAll(cargarFuentes);

  group('calculadora', () {
    testWidgets('más café y otro ratio cambian los vertidos', (t) async {
      final m = await abrirApp(t, entradas: Entradas(gramos: 29));
      await tocar(t, icono('Más café'));
      expect(find.text('30 g'), findsOneWidget);
      expect(find.text('345 g'), findsOneWidget);
      await tocar(t, icono('Menos ratio'));
      expect(find.text('1:15.5'), findsOneWidget);
      expect(find.text('465 g'), findsWidgets);
      expect((await m.almacen.ultimas()).ratio, 15.5);
    });

    testWidgets('escribir la cantidad exacta', (t) async {
      await abrirApp(t);
      await tocar(t, find.text('20 g'));
      await t.enterText(find.byType(TextField), '18,5');
      await tocarTexto(t, 'Aceptar');
      expect(find.text('18.5 g'), findsOneWidget);
    });

    testWidgets('por tazas calcula el café', (t) async {
      await abrirApp(
        t,
        entradas: Entradas(tazas: 5, mlPorTaza: 125, metodo: Metodo.chemex),
      );
      await tocarTexto(t, 'Por tazas');
      expect(find.text('45 g'), findsOneWidget);
      expect(find.text('720 g'), findsWidgets);
    });

    testWidgets('con inmersión no se puede elegir vertido', (t) async {
      await abrirApp(t);
      await tocarTexto(t, 'V60 02');
      await tocarTexto(t, 'Prensa francesa 1 L');
      expect(find.text('Inmersión'), findsOneWidget);
      expect(find.text('Baja el émbolo'), findsOneWidget);
      await tocarTexto(t, 'Inmersión');
      expect(find.text('Pulsos cortos'), findsNothing);
    });

    testWidgets('molienda fina avisa y ofrece bypass', (t) async {
      await abrirApp(t, entradas: Entradas(gramos: 30));
      await tocarTexto(t, 'Media');
      await tocarTexto(t, 'Fina');
      expect(find.textContaining('puede atascar'), findsOneWidget);
      expect(find.text('90 °C'), findsWidgets);
      await tocarTexto(t, 'Activar bypass');
      expect(find.textContaining('agrega 60 g'), findsOneWidget);
    });

    testWidgets('la temperatura se ajusta de a 2 grados', (t) async {
      final m = await abrirApp(t);
      await tocar(t, icono('Más temperatura'));
      expect(find.text('94 °C'), findsWidgets);
      expect((await m.almacen.ultimas()).ajusteTemperatura, 2);
    });

    testWidgets('dosis grande explica las tandas', (t) async {
      await abrirApp(t, entradas: Entradas(gramos: 52));
      expect(find.textContaining('2 tandas iguales de 26 g'), findsOneWidget);
    });
  });

  group('editar vertidos', () {
    testWidgets('cambia, muestra lo sugerido, guía y restaura', (t) async {
      final m = await abrirApp(t, entradas: Entradas(gramos: 30));
      await tocarTexto(t, 'Editar');
      await tocar(t, icono('Más tiempo de vertido 1'));
      await tocar(t, icono('Más báscula de bloom'));
      await tocarTexto(t, 'Listo');
      expect(find.text('Sugerido: 0:45'), findsOneWidget);
      expect(find.text('Sugerido: 75 g'), findsOneWidget);
      expect(find.text('0:50'), findsOneWidget);
      expect((await m.almacen.ultimas()).plan!.inicios, [0, 50, 95, 140]);

      await tocar(t, find.widgetWithText(FilledButton, 'Preparar'));
      await t.tap(find.text('Empezar'));
      await avanzar(t, m, 46);
      expect(m.dispositivo.avisos, hasLength(1));
      expect(find.text('80 g'), findsWidgets);
      await t.tap(icono('Salir'));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.text('Salir'));
      await t.pumpAndSettle();

      await tocarTexto(t, 'Editar');
      await tocarTexto(t, 'Usar sugeridos');
      await tocarTexto(t, 'Listo');
      expect(find.textContaining('Sugerido'), findsNothing);
      expect((await m.almacen.ultimas()).plan, isNull);
    });

    testWidgets('se puede escribir el tiempo y guardarlo en receta', (t) async {
      final m = await abrirApp(t, entradas: Entradas(gramos: 30));
      await tocarTexto(t, 'Editar');
      await tocarTexto(t, '1:30');
      await t.enterText(find.byType(TextField), '1:42');
      await tocarTexto(t, 'Aceptar');
      await tocarTexto(t, 'Listo');
      await tocarTexto(t, 'Guardar');
      await t.enterText(find.byType(TextField), 'Mía');
      await tocarTexto(t, 'Aceptar');
      final r = (await m.almacen.recetas()).single;
      expect(r.entradas.plan!.inicios, [0, 45, 102, 147]);
    });

    testWidgets('en inmersión solo se cambia la espera', (t) async {
      await abrirApp(t, entradas: Entradas(metodo: Metodo.prensa));
      await tocarTexto(t, 'Editar');
      expect(find.text('Toda el agua'), findsNothing);
      await tocar(t, icono('Más tiempo de baja el émbolo'));
      expect(find.text('4:05'), findsOneWidget);
      expect(find.text('Báscula'), findsNothing);
    });
  });

  group('temporizador', () {
    testWidgets('preparación completa hasta el historial', (t) async {
      final m = await abrirApp(t, entradas: Entradas(gramos: 30));

      await tocar(t, find.widgetWithText(FilledButton, 'Preparar'));
      expect(m.dispositivo.activa, isTrue);
      await t.tap(find.text('Empezar'));
      await avanzar(t, m, 41);
      expect(m.dispositivo.avisos, [(Aviso.prepara, true)]);
      expect(find.text('En 0:04, vierte hasta 210 g'), findsWidgets);
      await avanzar(t, m, 100);
      expect(m.dispositivo.avisos, hasLength(6));
      await avanzar(t, m, 60);
      await t.tap(find.text('Ya drenó'));
      await t.pumpAndSettle();
      expect(m.dispositivo.activa, isFalse);
      expect(find.textContaining('Tiempo: 3:21'), findsOneWidget);

      await tocar(t, icono('4 de 5'));
      await tocarTexto(t, 'Amargo o áspero');
      expect(find.text('Muele más grueso: media-gruesa'), findsOneWidget);
      await tocarTexto(t, 'Ver otra opción');
      await tocarTexto(t, 'Aplicar');
      await t.enterText(find.byType(TextField), 'Cacao');
      await tocarTexto(t, 'Guardar en historial');
      // La sugerencia quedó aplicada para la próxima.
      expect((await m.almacen.ultimas()).ajusteTemperatura, -2);
      await tocarTexto(t, 'Historial');
      expect(find.text('Cacao'), findsOneWidget);
      final r = (await m.almacen.historial()).single;
      expect(
        (r.calificacion, r.resultado, r.tiempos.single),
        (4, Resultado.amargo, 201),
      );
    });

    testWidgets('pausa, reinicia y apaga el sonido', (t) async {
      final m = await abrirApp(t);
      await tocar(t, find.widgetWithText(FilledButton, 'Preparar'));
      await tocar(t, icono('Apagar sonido'));
      await t.tap(find.text('Empezar'));
      await avanzar(t, m, 10);
      await t.tap(find.text('Pausar'));
      await avanzar(t, m, 60);
      expect(m.dispositivo.avisos, isEmpty);
      expect(find.text('0:10'), findsWidgets);
      await t.tap(find.text('Reanudar'));
      await avanzar(t, m, 31);
      expect(m.dispositivo.avisos, [(Aviso.prepara, false)]);
      await t.tap(find.text('Pausar'));
      await t.pump();
      await t.tap(find.text('Reiniciar'));
      await t.pump();
      expect(find.text('Empezar'), findsOneWidget);
      expect(await m.almacen.sonido(), isFalse);
    });

    testWidgets('al volver de segundo plano el tiempo es correcto', (t) async {
      final m = await abrirApp(t);
      await tocar(t, find.widgetWithText(FilledButton, 'Preparar'));
      await t.tap(find.text('Empezar'));
      await avanzar(t, m, 1);
      // Cinco minutos sin que la app dibuje nada.
      m.ahora = m.ahora.add(const Duration(minutes: 5));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text('5:01'), findsWidgets);
      expect(m.dispositivo.avisos, isEmpty);
    });

    testWidgets('dos tandas guardan dos tiempos', (t) async {
      final m = await abrirApp(t, entradas: Entradas(gramos: 52));
      await tocar(t, find.widgetWithText(FilledButton, 'Preparar'));
      expect(find.text('Tanda 1 de 2'), findsOneWidget);
      for (final b in ['Empezar', 'Empezar tanda 2']) {
        await t.tap(find.text(b));
        await avanzar(t, m, 200);
        await t.tap(find.text('Ya drenó'));
        await t.pump();
      }
      await t.pumpAndSettle();
      expect(find.textContaining('3:20 y 3:20'), findsOneWidget);
    });

    testWidgets('salir a mitad pide confirmar', (t) async {
      final m = await abrirApp(t);
      await tocar(t, find.widgetWithText(FilledButton, 'Preparar'));
      await t.tap(find.text('Empezar'));
      await avanzar(t, m, 3);
      await t.tap(icono('Salir'));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.text('Seguir'));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Pausar'), findsOneWidget);
      await t.tap(icono('Salir'));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.text('Salir'));
      await t.pumpAndSettle();
      expect(find.text('Vertidos'), findsOneWidget);
      expect(m.dispositivo.activa, isFalse);
    });
  });

  group('recetas', () {
    testWidgets('guardar, cambiar, actualizar y abrir', (t) async {
      final m = await abrirApp(t);
      await tocarTexto(t, 'Guardar');
      await t.enterText(find.byType(TextField), 'Domingo');
      await tocarTexto(t, 'Aceptar');
      expect(find.text('Domingo'), findsWidgets);
      expect(
        find.widgetWithText(FilledButton, 'Preparar').hitTestable(),
        findsOneWidget,
      );
      await tocar(t, icono('Más café'));
      await tocarTexto(t, 'Guardar');
      await tocarTexto(t, 'Actualizar Domingo');
      expect((await m.almacen.recetas()).single.entradas.gramos, 21);
      await tocar(t, icono('Más café'));
      await tocarTexto(t, 'Recetas');
      await tocar(t, find.widgetWithText(ListTile, 'Domingo'));
      expect(find.text('21 g'), findsOneWidget);
    });

    testWidgets('cambiar nombre, borrar y deshacer', (t) async {
      final m = await abrirApp(
        t,
        antes: (a) => a.crearReceta('Lunes', Entradas()),
      );
      await tocarTexto(t, 'Recetas');
      await tocar(t, find.byType(PopupMenuButton<VoidCallback>));
      await tocarTexto(t, 'Cambiar nombre');
      await t.enterText(find.byType(TextField), 'Martes');
      await tocarTexto(t, 'Aceptar');
      expect((await m.almacen.recetas()).single.nombre, 'Martes');
      await tocar(t, find.byType(PopupMenuButton<VoidCallback>));
      await tocarTexto(t, 'Borrar');
      expect(find.text('Aún no tienes recetas'), findsOneWidget);
      await tocarTexto(t, 'Deshacer');
      expect(find.text('Martes'), findsOneWidget);
    });
  });

  testWidgets('historial: repetir, borrar y deshacer', (t) async {
    await abrirApp(
      t,
      antes: (a) => a.guardarRegistro(
        Registro(
          fecha: DateTime(2026, 12, 20, 11, 9),
          entradas: Entradas(gramos: 27),
          tiempos: const [215],
          calificacion: 5,
          resultado: Resultado.bien,
          nota: '',
        ),
      ),
    );
    await tocarTexto(t, 'Historial');
    expect(find.text('20 dic 2026, 11:09'), findsOneWidget);
    await tocarTexto(t, 'Borrar');
    expect(find.text('Aún no hay preparaciones'), findsOneWidget);
    await tocarTexto(t, 'Deshacer');
    await tocarTexto(t, 'Repetir');
    expect(find.text('27 g'), findsOneWidget);
  });

  testWidgets('pantalla angosta y letra grande no desbordan', (t) async {
    final m = await abrirApp(
      t,
      entradas: Entradas(
        porTazas: true,
        tazas: 5,
        vertido: TipoVertido.cuatroSeis,
        molienda: Molienda.fina,
        usaBypass: true,
      ),
    );
    t.view.physicalSize = const Size(340, 640);
    t.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await t.pumpAndSettle();
    await t.drag(find.byType(ListView).first, const Offset(0, -2000));
    await t.pumpAndSettle();
    await tocar(t, find.widgetWithText(FilledButton, 'Preparar'));
    await t.tap(find.text('Empezar'));
    await avanzar(t, m, 50);
    expect(t.takeException(), isNull);
  });
}
