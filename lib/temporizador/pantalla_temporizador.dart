import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../calculo/entradas.dart';
import '../calculo/preparacion.dart';
import '../plataforma/dispositivo.dart';
import '../comun/formato.dart';
import '../comun/tema.dart';
import 'cronometro.dart';
import 'jarra.dart';

/// Guía una preparación completa, tanda por tanda. Al terminar llama a
/// [alTerminar] con los segundos reales de cada tanda.
class PantallaTemporizador extends StatefulWidget {
  const PantallaTemporizador({
    super.key,
    required this.entradas,
    required this.sonido,
    required this.alCambiarSonido,
    required this.alTerminar,
    this.dispositivo = const Dispositivo(),
    this.ahora = DateTime.now,
  });

  final Entradas entradas;
  final bool sonido;
  final ValueChanged<bool> alCambiarSonido;
  final ValueChanged<List<int>> alTerminar;
  final Dispositivo dispositivo;
  final DateTime Function() ahora;

  @override
  State<PantallaTemporizador> createState() => _PantallaTemporizadorState();
}

class _PantallaTemporizadorState extends State<PantallaTemporizador> {
  late final _p = Preparacion.calcular(widget.entradas);
  late final _cronometro = Cronometro(widget.ahora);
  late final _avisador = Avisador(_p.pasos);
  late bool _sonido = widget.sonido;
  final _tiempos = <int>[];
  Timer? _pulso;

  /// Ya empezó esta tanda, aunque esté en pausa.
  bool _empezada = false;

  @override
  void initState() {
    super.initState();
    unawaited(widget.dispositivo.pantallaActiva(true));
  }

  @override
  void dispose() {
    _pulso?.cancel();
    unawaited(widget.dispositivo.pantallaActiva(false));
    super.dispose();
  }

  void _latido(Timer _) {
    final aviso = _avisador.hasta(_cronometro.transcurrido);
    if (aviso != null) {
      unawaited(widget.dispositivo.avisar(aviso, sonido: _sonido));
    }
    setState(() {});
  }

  void _correr() => setState(() {
    _empezada = true;
    _cronometro.iniciar();
    _pulso ??= Timer.periodic(const Duration(milliseconds: 100), _latido);
  });

  void _pausar() => setState(() {
    _cronometro.pausar();
    _pulso?.cancel();
    _pulso = null;
  });

  void _reiniciar() {
    _pausar();
    setState(() {
      _empezada = false;
      _cronometro.reiniciar();
      _avisador.reiniciar();
    });
  }

  void _drenado() {
    _tiempos.add(_cronometro.transcurrido.inSeconds);
    _reiniciar();
    if (_tiempos.length == _p.tandas) widget.alTerminar(_tiempos);
  }

  Future<void> _salir() async {
    final seguro =
        !_empezada && _tiempos.isEmpty ||
        await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('¿Salir de la preparación?'),
                content: const Text('Se pierde el tiempo de esta preparación.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Seguir'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Salir'),
                  ),
                ],
              ),
            ) ==
            true;
    if (seguro && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final m = Momento(_p.pasos, _cronometro.transcurrido);
    final cama = _p.camaPorTanda;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) unawaited(_salir());
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: _salir,
            icon: const Icon(Icons.close, semanticLabel: 'Salir'),
          ),
          titleSpacing: 0,
          title: Text(
            _p.tandas > 1
                ? 'Tanda ${_tiempos.length + 1} de ${_p.tandas}'
                : widget.entradas.metodo.etiqueta,
          ),
          actions: [
            IconButton(
              onPressed: () {
                setState(() => _sonido = !_sonido);
                widget.alCambiarSonido(_sonido);
              },
              icon: Icon(
                _sonido ? Icons.volume_up_outlined : Icons.volume_off_outlined,
                semanticLabel: _sonido ? 'Apagar sonido' : 'Encender sonido',
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Jarra(
                nivel: _empezada ? m.gramos / cama : 0,
                marcas: [
                  for (final paso in _p.pasos)
                    if (paso.vierte)
                      (paso.acumulado / cama, '${paso.acumulado}'),
                ],
                contenido: (tinta) =>
                    _empezada ? _Guia(m, _p, tinta) : _Listo(_p, tinta),
              ),
            ),
            _Controles(
              empezada: _empezada,
              corriendo: _cronometro.corriendo,
              ultimo: m.siguiente == null,
              textoInicio: _tiempos.isEmpty
                  ? 'Empezar'
                  : 'Empezar tanda ${_tiempos.length + 1}',
              correr: _correr,
              pausar: _pausar,
              reiniciar: _reiniciar,
              drenado: _drenado,
            ),
          ],
        ),
      ),
    );
  }
}

/// Antes de empezar: qué tener a mano.
class _Listo extends StatelessWidget {
  const _Listo(this.p, this.tinta);
  final Preparacion p;
  final Color tinta;

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    return _Ajustado(
      children: [
        Text('Ten listo', style: t.titleLarge?.copyWith(color: tinta)),
        const SizedBox(height: 16),
        for (final linea in [
          '${num1(p.cafePorTanda)} g de café',
          '${p.camaPorTanda} g de agua a ${p.temperatura} °C',
          if (p.bypassTotal > 0) '${p.bypassTotal} g más para el bypass',
          'Báscula en cero',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(linea, style: t.headlineMedium?.copyWith(color: tinta)),
          ),
      ],
    );
  }
}

class _Guia extends StatelessWidget {
  const _Guia(this.m, this.p, this.tinta);
  final Momento m;
  final Preparacion p;
  final Color tinta;

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    TextStyle? e(TextStyle? x) => x?.copyWith(color: tinta);
    final a = m.actual;
    return _Ajustado(
      children: [
        Text(
          reloj(m.t.inSeconds),
          style: e(t.displayMedium),
          semanticsLabel: 'Tiempo ${reloj(m.t.inSeconds)}',
        ),
        const SizedBox(height: 28),
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a.nombre, style: e(t.titleLarge)),
              if (a.vierte) ...[
                Text('${a.acumulado} g', style: e(t.displayLarge)),
                Text(
                  m.vertiendo
                      ? 'Vierte ${a.agua} g a ${p.temperatura} °C'
                      : m.siguiente == null
                      ? 'Deja drenar'
                      : 'Espera',
                  style: e(t.titleLarge),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 28),
        if (m.siguiente case final s?)
          Text(
            s.vierte
                ? 'En ${reloj(m.faltan)}, vierte hasta ${s.acumulado} g'
                : 'En ${reloj(m.faltan)}: ${s.nombre.toLowerCase()}',
            style: e(t.titleLarge),
          )
        else
          Text('Termina hacia ${reloj(p.finEstimado)}', style: e(t.titleLarge)),
      ],
    );
  }
}

/// Bloque centrado que se encoge si la letra grande no cabe.
class _Ajustado extends StatelessWidget {
  const _Ajustado({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(margen, 16, 64, 16),
    child: Align(
      alignment: Alignment.centerLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    ),
  );
}

class _Controles extends StatelessWidget {
  const _Controles({
    required this.empezada,
    required this.corriendo,
    required this.ultimo,
    required this.textoInicio,
    required this.correr,
    required this.pausar,
    required this.reiniciar,
    required this.drenado,
  });

  final bool empezada, corriendo, ultimo;
  final String textoInicio;
  final VoidCallback correr, pausar, reiniciar, drenado;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colores.fondo,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(margen, 14, margen, 14),
        child: Row(children: _botones()),
      ),
    ),
  );

  List<Widget> _botones() {
    Widget ancho(Widget w) => Expanded(child: w);
    if (!empezada) {
      return [ancho(FilledButton(onPressed: correr, child: Text(textoInicio)))];
    }
    if (!corriendo) {
      return [
        ancho(
          OutlinedButton(onPressed: reiniciar, child: const Text('Reiniciar')),
        ),
        const SizedBox(width: 10),
        ancho(FilledButton(onPressed: correr, child: const Text('Reanudar'))),
      ];
    }
    return [
      ancho(OutlinedButton(onPressed: pausar, child: const Text('Pausar'))),
      if (ultimo) ...[
        const SizedBox(width: 10),
        ancho(FilledButton(onPressed: drenado, child: const Text('Ya drenó'))),
      ],
    ];
  }
}
