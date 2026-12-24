import 'package:material_ui/material_ui.dart';

import '../calculo/entradas.dart';
import '../calculo/preparacion.dart';
import '../comun/formato.dart';
import '../comun/piezas.dart';
import '../comun/tema.dart';
import 'edicion.dart';

/// Modifica tiempo y agua de cada paso, con lo sugerido siempre a la vista.
class PantallaEdicion extends StatefulWidget {
  const PantallaEdicion({
    super.key,
    required this.entradas,
    required this.alCambiar,
  });

  final Entradas entradas;
  final ValueChanged<Entradas> alCambiar;

  @override
  State<PantallaEdicion> createState() => _PantallaEdicionState();
}

class _PantallaEdicionState extends State<PantallaEdicion> {
  late Entradas _e = widget.entradas;

  void _cambiar(Entradas e) {
    setState(() => _e = e);
    widget.alCambiar(e);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    final pasos = Preparacion.calcular(_e).pasos;
    final sugeridos = Preparacion.calcular(_e.conPlan(null)).pasos;
    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: const Text('Editar vertidos')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(margen, 4, margen, 24),
              children: [
                Text(
                  'Al mover un paso, los siguientes se corren lo mismo.',
                  style: t.bodyMedium,
                ),
                for (final (i, p) in pasos.indexed)
                  _Editor(
                    pasos: pasos,
                    i: i,
                    sugerido: sugeridos[i],
                    alMover: (s) => _cambiar(moverInicio(_e, i, s)),
                    alVerter: (g) => _cambiar(cambiarAcumulado(_e, i, g)),
                    key: ValueKey(p.nombre),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(margen, 8, margen, 14),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _e.plan == null
                          ? null
                          : () => _cambiar(_e.conPlan(null)),
                      child: const Text('Usar sugeridos'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Listo'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Editor extends StatelessWidget {
  const _Editor({
    super.key,
    required this.pasos,
    required this.i,
    required this.sugerido,
    required this.alMover,
    required this.alVerter,
  });

  final List<Paso> pasos;
  final int i;
  final Paso sugerido;
  final ValueChanged<int> alMover;
  final ValueChanged<int> alVerter;

  @override
  Widget build(BuildContext context) {
    final p = pasos[i];
    // El primero siempre empieza en cero; el último siempre cierra el total.
    final mueve = i > 0;
    final vierte = p.vierte && i + 1 < pasos.length && pasos[i + 1].vierte;
    if (!mueve && !vierte) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p.nombre, style: context.textos.titleMedium),
          Text(
            [
              'Sugerido: ${reloj(sugerido.inicio)}',
              if (p.vierte) 'hasta ${sugerido.acumulado} g',
            ].join(', '),
            style: context.textos.bodySmall,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (mueve) Expanded(child: _tiempo(p)),
              if (mueve && vierte) const SizedBox(width: 10),
              if (vierte) Expanded(child: _bascula(p)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tiempo(Paso p) {
    final (minimo, maximo) = limitesInicio(pasos, i);
    return Selector(
      etiqueta: 'Tiempo',
      contexto: p.nombre,
      texto: reloj(p.inicio),
      valor: p.inicio.toDouble(),
      paso: 5,
      min: minimo.toDouble(),
      max: maximo.toDouble(),
      escrito: reloj(p.inicio),
      leer: leerReloj,
      alCambiar: (v) => alMover(v.round()),
    );
  }

  Widget _bascula(Paso p) {
    final (minimo, maximo) = limitesAcumulado(pasos, i);
    return Selector(
      etiqueta: 'Báscula',
      contexto: p.nombre,
      texto: '${p.acumulado} g',
      valor: p.acumulado.toDouble(),
      paso: 5,
      min: minimo.toDouble(),
      max: maximo.toDouble(),
      alCambiar: (v) => alVerter(v.round()),
    );
  }
}
