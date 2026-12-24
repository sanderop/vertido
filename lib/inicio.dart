import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'calculadora/pantalla_calculadora.dart';
import 'calculo/entradas.dart';
import 'plataforma/dispositivo.dart';
import 'comun/piezas.dart';
import 'guardado/almacen.dart';
import 'guardado/pantalla_historial.dart';
import 'guardado/pantalla_recetas.dart';
import 'guardado/pantalla_registro.dart';
import 'temporizador/pantalla_temporizador.dart';

/// Datos ya leídos, para que la primera pantalla salga completa.
typedef Arranque = ({
  Entradas entradas,
  List<Receta> recetas,
  List<Registro> historial,
  bool sonido,
});

Future<Arranque> leerArranque(Almacen a) async => (
  entradas: await a.ultimas(),
  recetas: await a.recetas(),
  historial: await a.historial(),
  sonido: await a.sonido(),
);

/// Único dueño del estado de la app.
class Inicio extends StatefulWidget {
  const Inicio({
    super.key,
    required this.almacen,
    required this.arranque,
    this.dispositivo = const Dispositivo(),
    this.ahora = DateTime.now,
  });

  final Almacen almacen;
  final Arranque arranque;
  final Dispositivo dispositivo;
  final DateTime Function() ahora;

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  late Entradas _entradas = widget.arranque.entradas;
  late List<Receta> _recetas = widget.arranque.recetas;
  late List<Registro> _historial = widget.arranque.historial;
  late bool _sonido = widget.arranque.sonido;
  int _pestana = 0;

  /// Receta abierta en la calculadora.
  int? _recetaId;

  Receta? get _abierta => _recetas.where((r) => r.id == _recetaId).firstOrNull;

  Future<void> _recargar() async {
    final recetas = await widget.almacen.recetas();
    final historial = await widget.almacen.historial();
    if (!mounted) return;
    setState(() {
      _recetas = recetas;
      _historial = historial;
    });
  }

  void _cambiar(Entradas e) {
    setState(() => _entradas = e);
    unawaited(widget.almacen.recordar(e));
  }

  void _abrir(Entradas e, {int? receta}) {
    _cambiar(e);
    setState(() {
      _recetaId = receta;
      _pestana = 0;
    });
  }

  void _decir(String texto, {VoidCallback? deshacer}) =>
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(texto),
            // Por encima del botón Preparar, para no taparlo.
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 84),
            action: deshacer == null
                ? null
                : SnackBarAction(label: 'Deshacer', onPressed: deshacer),
          ),
        );

  Future<void> _guardarReceta() async {
    final abierta = _abierta;
    if (abierta != null) {
      final actualizar = await elegir<bool>(
        context,
        titulo: 'Guardar receta',
        opciones: const [true, false],
        actual: true,
        nombre: (a) =>
            a ? 'Actualizar ${abierta.nombre}' : 'Guardar como nueva',
      );
      if (actualizar == null || !mounted) return;
      if (actualizar) {
        await widget.almacen.actualizarReceta(
          Receta(id: abierta.id, nombre: abierta.nombre, entradas: _entradas),
        );
        await _recargar();
        _decir('Receta actualizada');
        return;
      }
    }
    final nombre = await pedirTexto(context, titulo: 'Nombre de la receta');
    if (nombre == null) return;
    final nueva = await widget.almacen.crearReceta(nombre, _entradas);
    await _recargar();
    if (!mounted) return;
    setState(() => _recetaId = nueva.id);
    _decir('Receta guardada');
  }

  Future<void> _borrarReceta(Receta r) async {
    await widget.almacen.borrarReceta(r.id);
    await _recargar();
    if (!mounted) return;
    _decir(
      'Receta borrada',
      deshacer: () async {
        await widget.almacen.crearReceta(r.nombre, r.entradas);
        await _recargar();
      },
    );
  }

  Future<void> _renombrar(Receta r, String nombre) async {
    await widget.almacen.actualizarReceta(
      Receta(id: r.id, nombre: nombre, entradas: r.entradas),
    );
    await _recargar();
  }

  Future<void> _borrarRegistro(Registro r) async {
    await widget.almacen.borrarRegistro(r.id!);
    await _recargar();
    if (!mounted) return;
    _decir(
      'Preparación borrada',
      deshacer: () async {
        await widget.almacen.guardarRegistro(r);
        await _recargar();
      },
    );
  }

  void _preparar() {
    final entradas = _entradas;
    final navegador = Navigator.of(context);
    unawaited(
      navegador.push(
        MaterialPageRoute<void>(
          builder: (_) => PantallaTemporizador(
            entradas: entradas,
            sonido: _sonido,
            dispositivo: widget.dispositivo,
            ahora: widget.ahora,
            alCambiarSonido: (s) {
              _sonido = s;
              unawaited(widget.almacen.ponSonido(s));
            },
            alTerminar: (tiempos) => navegador.pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => PantallaRegistro(
                  entradas: entradas,
                  tiempos: tiempos,
                  alGuardar: (r) async {
                    await widget.almacen.guardarRegistro(r);
                    await _recargar();
                  },
                  alAplicar: _cambiar,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _pestana,
      children: [
        PantallaCalculadora(
          entradas: _entradas,
          nombreReceta: _abierta?.nombre,
          alCambiar: _cambiar,
          alGuardar: _guardarReceta,
          alIniciar: _preparar,
        ),
        PantallaRecetas(
          recetas: _recetas,
          alAbrir: (r) => _abrir(r.entradas, receta: r.id),
          alRenombrar: _renombrar,
          alBorrar: _borrarReceta,
        ),
        PantallaHistorial(
          registros: _historial,
          alRepetir: (r) => _abrir(r.entradas),
          alBorrar: _borrarRegistro,
        ),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _pestana,
      onDestinationSelected: (i) => setState(() => _pestana = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.coffee_maker_outlined),
          label: 'Preparar',
        ),
        NavigationDestination(
          icon: Icon(Icons.bookmark_outline),
          label: 'Recetas',
        ),
        NavigationDestination(icon: Icon(Icons.history), label: 'Historial'),
      ],
    ),
  );
}
