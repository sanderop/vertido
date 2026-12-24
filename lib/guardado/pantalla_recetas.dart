import 'package:material_ui/material_ui.dart';

import '../comun/formato.dart';
import '../comun/piezas.dart';
import '../comun/tema.dart';
import 'almacen.dart';

class PantallaRecetas extends StatelessWidget {
  const PantallaRecetas({
    super.key,
    required this.recetas,
    required this.alAbrir,
    required this.alRenombrar,
    required this.alBorrar,
  });

  final List<Receta> recetas;
  final ValueChanged<Receta> alAbrir;
  final void Function(Receta, String) alRenombrar;
  final ValueChanged<Receta> alBorrar;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Recetas')),
    body: recetas.isEmpty
        ? const Vacio(
            titulo: 'Aún no tienes recetas',
            ayuda: 'En Preparar, toca Guardar para conservar una combinación.',
          )
        : ListView.separated(
            padding: const EdgeInsets.fromLTRB(margen, 4, margen, 24),
            itemCount: recetas.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) => _fila(context, recetas[i]),
          ),
  );

  Widget _fila(BuildContext context, Receta r) => Panel(
    child: ListTile(
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      title: Text(r.nombre, style: context.textos.titleMedium),
      subtitle: Text(resumen(r.entradas), style: context.textos.bodySmall),
      onTap: () => alAbrir(r),
      trailing: PopupMenuButton<VoidCallback>(
        tooltip: 'Opciones de ${r.nombre}',
        onSelected: (accion) => accion(),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: () async {
              final nombre = await pedirTexto(
                context,
                titulo: 'Nombre de la receta',
                inicial: r.nombre,
              );
              if (nombre != null) alRenombrar(r, nombre);
            },
            child: const Text('Cambiar nombre'),
          ),
          PopupMenuItem(value: () => alBorrar(r), child: const Text('Borrar')),
        ],
      ),
    ),
  );
}
