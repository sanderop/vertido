import 'package:material_ui/material_ui.dart';

import '../ajuste/ajuste.dart';
import '../calculo/entradas.dart';
import '../calculo/preparacion.dart';
import '../comun/formato.dart';
import '../comun/tema.dart';
import 'almacen.dart';
import 'sugerencia.dart';

/// Al terminar: bypass pendiente, cómo quedó y qué cambiar la próxima vez.
class PantallaRegistro extends StatefulWidget {
  const PantallaRegistro({
    super.key,
    required this.entradas,
    required this.tiempos,
    required this.alGuardar,
    required this.alAplicar,
  });

  final Entradas entradas;
  final List<int> tiempos;
  final Future<void> Function(Registro) alGuardar;
  final ValueChanged<Entradas> alAplicar;

  @override
  State<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends State<PantallaRegistro> {
  final _nota = TextEditingController();
  int? _calificacion;
  Resultado? _resultado;
  Entradas? _proxima;
  bool _guardando = false;

  @override
  void dispose() {
    _nota.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    setState(() => _guardando = true);
    try {
      await widget.alGuardar(
        Registro(
          fecha: DateTime.now(),
          entradas: widget.entradas,
          tiempos: widget.tiempos,
          calificacion: _calificacion,
          resultado: _resultado,
          nota: _nota.text.trim(),
        ),
      );
    } on Exception {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar. Intenta de nuevo.')),
      );
      return;
    }
    if (!mounted) return;
    if (_proxima case final e?) widget.alAplicar(e);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    final p = Preparacion.calcular(widget.entradas);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, semanticLabel: 'Salir sin guardar'),
        ),
        titleSpacing: 0,
        title: const Text('¿Cómo quedó?'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(margen, 4, margen, 24),
              children: [
                if (p.bypassTotal > 0) ...[
                  Text(
                    'Agrega ${p.bypassTotal} g de agua a la jarra y mezcla',
                    style: t.headlineMedium,
                  ),
                  const SizedBox(height: 20),
                ],
                Text(resumen(widget.entradas), style: t.bodyMedium),
                Text(
                  'Tiempo: ${widget.tiempos.map(reloj).join(' y ')}. '
                  'Estimado: ${reloj(p.finEstimado)}',
                  style: t.bodyMedium,
                ),
                const SizedBox(height: 24),
                Text('Calificación', style: t.titleMedium),
                Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      IconButton(
                        onPressed: () => setState(() => _calificacion = i),
                        iconSize: 34,
                        constraints: const BoxConstraints(
                          minWidth: 52,
                          minHeight: 52,
                        ),
                        color: context.colores.acento,
                        icon: Icon(
                          i <= (_calificacion ?? 0)
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          semanticLabel: '$i de 5',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('En taza', style: t.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final r in Resultado.values)
                      ChoiceChip(
                        label: Text(r.etiqueta),
                        labelStyle: t.titleSmall?.copyWith(
                          color: r == _resultado
                              ? context.colores.sobreAcento
                              : null,
                        ),
                        showCheckmark: false,
                        selectedColor: context.colores.acento,
                        backgroundColor: context.colores.superficie,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(radio),
                          side: BorderSide(color: context.colores.linea),
                        ),
                        selected: r == _resultado,
                        onSelected: (s) => setState(() {
                          _resultado = s ? r : null;
                          _proxima = null;
                        }),
                      ),
                  ],
                ),
                if (_resultado case final r?)
                  TarjetaSugerencia(
                    key: ValueKey(r),
                    resultado: r,
                    entradas: widget.entradas,
                    elegida: _proxima,
                    alElegir: (e) => setState(() => _proxima = e),
                  ),
                const SizedBox(height: 24),
                TextField(
                  controller: _nota,
                  maxLines: 3,
                  minLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  style: t.bodyLarge,
                  decoration: const InputDecoration(
                    labelText: 'Nota de sabor',
                    hintText: 'Panela, cítrico, café de Jardín',
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(margen, 8, margen, 14),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _guardando ? null : _guardar,
                  child: const Text('Guardar en historial'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
