import 'package:material_ui/material_ui.dart';

import '../ajuste/ajuste.dart';
import '../calculo/entradas.dart';
import '../comun/piezas.dart';
import '../comun/tema.dart';

/// Un cambio a la vez, para saber qué fue lo que funcionó.
class TarjetaSugerencia extends StatefulWidget {
  const TarjetaSugerencia({
    super.key,
    required this.resultado,
    required this.entradas,
    required this.elegida,
    required this.alElegir,
  });

  final Resultado resultado;
  final Entradas entradas;

  /// Entradas de la sugerencia aceptada, o nulo.
  final Entradas? elegida;
  final ValueChanged<Entradas?> alElegir;

  @override
  State<TarjetaSugerencia> createState() => _TarjetaSugerenciaState();
}

class _TarjetaSugerenciaState extends State<TarjetaSugerencia> {
  late final _opciones = sugerir(widget.resultado, widget.entradas);
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.resultado == Resultado.bien) return const SizedBox.shrink();
    final t = context.textos;
    if (_opciones.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Text(
          'No queda un ajuste claro con este equipo y esta molienda. '
          'Prueba con otro método.',
          style: t.bodyMedium,
        ),
      );
    }
    final s = _opciones[_i];
    final elegida = identical(widget.elegida, s.entradas);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Panel(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Próxima vez, cambia solo esto', style: t.labelSmall),
              const SizedBox(height: 2),
              Text(s.texto, style: t.titleLarge),
              Wrap(
                children: [
                  TextButton.icon(
                    onPressed: () =>
                        widget.alElegir(elegida ? null : s.entradas),
                    icon: Icon(elegida ? Icons.check : Icons.add),
                    label: Text(elegida ? 'Se aplicará' : 'Aplicar'),
                  ),
                  if (_opciones.length > 1)
                    TextButton(
                      onPressed: () {
                        widget.alElegir(null);
                        setState(() => _i = (_i + 1) % _opciones.length);
                      },
                      child: const Text('Ver otra opción'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
