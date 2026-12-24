import 'package:material_ui/material_ui.dart';

import '../calculo/entradas.dart';
import '../calculo/preparacion.dart';
import '../comun/formato.dart';
import '../comun/tema.dart';

/// Los pasos con su tiempo, agua y temperatura. La línea bajo cada fila
/// muestra cuánta agua de la cama ha caído hasta ahí.
class TablaVertidos extends StatelessWidget {
  const TablaVertidos(this.e, this.p, {super.key, required this.alEditar});
  final VoidCallback alEditar;
  final Entradas e;
  final Preparacion p;

  @override
  Widget build(BuildContext context) {
    final sugeridos = e.plan == null
        ? p.pasos
        : Preparacion.calcular(e.conPlan(null)).pasos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Vertidos', style: context.textos.titleLarge)),
            TextButton.icon(
              onPressed: alEditar,
              icon: const Icon(Icons.tune),
              label: const Text('Editar'),
            ),
          ],
        ),
        if (p.tandas > 1)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${num1(p.cafe)} g no caben de una vez en ${e.metodo.etiqueta}. '
              'Haz ${p.tandas} tandas iguales de ${num1(p.cafePorTanda)} g; '
              'esta es una.',
              style: context.textos.bodyMedium,
            ),
          ),
        const SizedBox(height: 12),
        _fila(
          context,
          ['Tiempo', 'Paso', 'Vierte', 'Báscula'],
          context.textos.labelSmall!,
          context.textos.labelSmall!,
        ),
        for (final (i, paso) in p.pasos.indexed) ...[
          const SizedBox(height: 10),
          _fila(
            context,
            [
              reloj(paso.inicio),
              paso.nombre,
              paso.vierte ? '${paso.agua} g' : '',
              paso.vierte ? '${paso.acumulado} g' : '',
            ],
            context.textos.bodyLarge!,
            context.textos.titleMedium!,
            detalle: paso.vierte ? '${p.temperatura} °C' : null,
          ),
          if (_sugerido(paso, sugeridos[i]) case final String s)
            Text(s, style: context.textos.labelSmall),
          const SizedBox(height: 6),
          _Avance(paso.acumulado / p.camaPorTanda),
        ],
        const SizedBox(height: 10),
        _fila(
          context,
          ['~${reloj(p.finEstimado)}', 'Termina de drenar', '', ''],
          context.textos.bodySmall!,
          context.textos.bodySmall!,
        ),
        if (p.bypassTotal > 0)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              'Al final, agrega ${p.bypassTotal} g de agua directo a la jarra.',
              style: context.textos.titleSmall,
            ),
          ),
      ],
    );
  }

  /// Qué decía la receta sugerida, solo donde la persona la cambió.
  static String? _sugerido(Paso propio, Paso sugerido) {
    final cambios = [
      if (propio.inicio != sugerido.inicio) reloj(sugerido.inicio),
      if (propio.acumulado != sugerido.acumulado) '${sugerido.acumulado} g',
    ];
    return cambios.isEmpty ? null : 'Sugerido: ${cambios.join(', ')}';
  }

  Widget _fila(
    BuildContext context,
    List<String> celdas,
    TextStyle normal,
    TextStyle destacado, {
    String? detalle,
  }) => MergeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(flex: 4, child: Text(celdas[0], style: destacado)),
        Expanded(
          flex: celdas[2].isEmpty ? 14 : 7,
          child: Text.rich(
            TextSpan(
              text: celdas[1],
              style: normal,
              children: [
                if (detalle != null)
                  TextSpan(
                    text: '  $detalle',
                    style: context.textos.labelSmall,
                  ),
              ],
            ),
          ),
        ),
        if (celdas[2].isNotEmpty) ...[
          Expanded(
            flex: 3,
            child: Text(celdas[2], style: normal, textAlign: TextAlign.end),
          ),
          Expanded(
            flex: 4,
            child: Text(celdas[3], style: destacado, textAlign: TextAlign.end),
          ),
        ],
      ],
    ),
  );
}

class _Avance extends StatelessWidget {
  const _Avance(this.fraccion);
  final double fraccion;

  @override
  Widget build(BuildContext context) => Container(
    height: 3,
    color: context.colores.linea,
    alignment: Alignment.centerLeft,
    child: FractionallySizedBox(
      widthFactor: fraccion.clamp(0, 1),
      child: ColoredBox(
        color: context.colores.cafe,
        child: const SizedBox.expand(),
      ),
    ),
  );
}
