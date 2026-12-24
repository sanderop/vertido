import 'package:material_ui/material_ui.dart';

import '../comun/formato.dart';
import '../comun/piezas.dart';
import '../comun/tema.dart';
import 'almacen.dart';

class PantallaHistorial extends StatelessWidget {
  const PantallaHistorial({
    super.key,
    required this.registros,
    required this.alRepetir,
    required this.alBorrar,
  });

  final List<Registro> registros;
  final ValueChanged<Registro> alRepetir;
  final ValueChanged<Registro> alBorrar;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Historial')),
    body: registros.isEmpty
        ? const Vacio(
            titulo: 'Aún no hay preparaciones',
            ayuda: 'Cuando termines una con el temporizador, aparecerá aquí.',
          )
        : ListView.separated(
            padding: const EdgeInsets.fromLTRB(margen, 4, margen, 24),
            itemCount: registros.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) => _fila(context, registros[i]),
          ),
  );

  Widget _fila(BuildContext context, Registro r) {
    final t = context.textos;
    return Panel(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(fechaCorta(r.fecha), style: t.labelSmall)),
                if (r.calificacion case final c?)
                  Semantics(
                    label: '$c de 5',
                    child: Row(
                      children: [
                        for (var i = 1; i <= 5; i++)
                          Icon(
                            i <= c
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 18,
                            color: context.colores.acento,
                          ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(resumen(r.entradas), style: t.titleMedium),
            Text(
              [
                'Tiempo ${r.tiempos.map(reloj).join(' y ')}',
                ?r.resultado?.etiqueta,
              ].join('. '),
              style: t.bodySmall,
            ),
            if (r.nota.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(r.nota, style: t.bodyMedium),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => alBorrar(r),
                  child: const Text('Borrar'),
                ),
                TextButton(
                  onPressed: () => alRepetir(r),
                  child: const Text('Repetir'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
