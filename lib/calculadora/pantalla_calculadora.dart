import 'package:material_ui/material_ui.dart';

import '../calculo/entradas.dart';
import '../calculo/metodos.dart';
import '../calculo/preparacion.dart';
import '../comun/formato.dart';
import '../comun/piezas.dart';
import '../comun/tema.dart';
import 'pantalla_edicion.dart';
import 'tabla_vertidos.dart';

class PantallaCalculadora extends StatelessWidget {
  const PantallaCalculadora({
    super.key,
    required this.entradas,
    required this.nombreReceta,
    required this.alCambiar,
    required this.alGuardar,
    required this.alIniciar,
  });

  final Entradas entradas;

  /// Receta abierta, si hay una.
  final String? nombreReceta;
  final ValueChanged<Entradas> alCambiar;
  final VoidCallback alGuardar;
  final VoidCallback alIniciar;

  @override
  Widget build(BuildContext context) {
    final e = entradas;
    final p = Preparacion.calcular(e);
    return Scaffold(
      appBar: AppBar(
        title: Text(nombreReceta ?? 'Vertido'),
        actions: [
          TextButton.icon(
            onPressed: alGuardar,
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Guardar'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(margen, 4, margen, 24),
              children: [
                _Cantidad(e, alCambiar),
                const SizedBox(height: 16),
                _Totales(e, p),
                const SizedBox(height: 16),
                _Equipo(e, alCambiar),
                if (p.aviso != null) _Aviso(e, p, alCambiar),
                const SizedBox(height: 28),
                TablaVertidos(
                  e,
                  p,
                  alEditar: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          PantallaEdicion(entradas: e, alCambiar: alCambiar),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                _Opciones(e, p, alCambiar),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(margen, 8, margen, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: alIniciar,
                child: const Text('Preparar'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dos columnas que crecen juntas con el tamaño de letra.
class _Par extends StatelessWidget {
  const _Par(this.a, this.b);
  final Widget a;
  final Widget b;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: a),
        const SizedBox(width: 10),
        Expanded(child: b),
      ],
    ),
  );
}

class _Cantidad extends StatelessWidget {
  const _Cantidad(this.e, this.alCambiar);
  final Entradas e;
  final ValueChanged<Entradas> alCambiar;

  @override
  Widget build(BuildContext context) {
    final ratio = Selector(
      etiqueta: 'Ratio',
      texto: '1:${num1(e.ratio)}',
      valor: e.ratio,
      paso: 0.5,
      min: Entradas.ratioMin,
      max: Entradas.ratioMax,
      alCambiar: (v) => alCambiar(e.copyWith(ratio: v)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Por gramos')),
            ButtonSegment(value: true, label: Text('Por tazas')),
          ],
          selected: {e.porTazas},
          onSelectionChanged: (s) => alCambiar(e.copyWith(porTazas: s.first)),
        ),
        const SizedBox(height: 10),
        if (e.porTazas) ...[
          _Par(
            Selector(
              etiqueta: 'Tazas',
              texto: '${e.tazas}',
              valor: e.tazas.toDouble(),
              paso: 1,
              min: 1,
              max: Entradas.tazasMax.toDouble(),
              alCambiar: (v) => alCambiar(e.copyWith(tazas: v.round())),
            ),
            Selector(
              etiqueta: 'Por taza',
              texto: '${e.mlPorTaza} ml',
              valor: e.mlPorTaza.toDouble(),
              paso: 25,
              min: Entradas.mlMin.toDouble(),
              max: Entradas.mlMax.toDouble(),
              alCambiar: (v) => alCambiar(e.copyWith(mlPorTaza: v.round())),
            ),
          ),
          const SizedBox(height: 10),
          ratio,
        ] else
          _Par(
            Selector(
              etiqueta: 'Café',
              texto: '${num1(e.gramos)} g',
              valor: e.gramos,
              paso: 1,
              min: Entradas.gramosMin,
              max: Entradas.gramosMax,
              alCambiar: (v) => alCambiar(e.copyWith(gramos: v)),
            ),
            ratio,
          ),
      ],
    );
  }
}

class _Totales extends StatelessWidget {
  const _Totales(this.e, this.p);
  final Entradas e;
  final Preparacion p;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (e.porTazas) _dato(context, '${num1(p.cafe)} g', 'café'),
      _dato(context, '${p.aguaTotal} g', 'agua'),
      _dato(context, '${p.enTaza} ml', 'en jarra'),
      _dato(context, '${p.temperatura} °C', 'temperatura'),
    ],
  );

  Widget _dato(BuildContext context, String valor, String nombre) => Expanded(
    child: MergeSemantics(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(valor, style: context.textos.headlineSmall),
          ),
          Text(
            nombre,
            style: context.textos.labelSmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

class _Equipo extends StatelessWidget {
  const _Equipo(this.e, this.alCambiar);
  final Entradas e;
  final ValueChanged<Entradas> alCambiar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Par(
        _celda<Metodo>(
          context,
          titulo: 'Método',
          opciones: Metodo.values,
          actual: e.metodo,
          nombre: (m) => m.etiqueta,
          detalle: (m) =>
              'Hasta ${m.dosisMax} g por tanda. Molienda '
              '${m.moliendaMin.etiqueta.toLowerCase()}',
          alElegir: (m) => e.copyWith(metodo: m),
        ),
        e.metodo.esInmersion
            ? const _Fija(titulo: 'Vertido', valor: 'Inmersión')
            : _celda<TipoVertido>(
                context,
                titulo: 'Vertido',
                opciones: TipoVertido.values,
                actual: e.vertido,
                nombre: (v) => v.etiqueta,
                detalle: (v) => v.efecto,
                alElegir: (v) => e.copyWith(vertido: v),
              ),
      ),
      const SizedBox(height: 10),
      _Par(
        _celda<Molienda>(
          context,
          titulo: 'Tu molienda',
          opciones: Molienda.values,
          actual: e.molienda,
          nombre: (m) => m.etiqueta,
          detalle: (m) =>
              m == e.moliendaSugerida.$1 || m == e.moliendaSugerida.$2
              ? 'Sugerida para ${e.metodo.etiqueta}'
                    '${e.usaCuatroSeis ? ' en 4:6' : ''}'
              : null,
          alElegir: (m) => e.copyWith(molienda: m),
        ),
        _celda<Tueste>(
          context,
          titulo: 'Tueste',
          opciones: Tueste.values,
          actual: e.tueste,
          nombre: (t) => t.etiqueta,
          detalle: (t) => '${t.temperatura} °C',
          alElegir: (t) => e.copyWith(tueste: t),
        ),
      ),
      if (e.usaCuatroSeis) ...[
        const SizedBox(height: 14),
        _segmentos('Sabor', Sabor.values, e.sabor, (s) => s.etiqueta, (s) {
          alCambiar(e.copyWith(sabor: s));
        }),
        const SizedBox(height: 10),
        _segmentos('Fuerza', Fuerza.values, e.fuerza, (f) => f.etiqueta, (f) {
          alCambiar(e.copyWith(fuerza: f));
        }),
      ],
    ],
  );

  Widget _celda<T>(
    BuildContext context, {
    required String titulo,
    required List<T> opciones,
    required T actual,
    required String Function(T) nombre,
    required String? Function(T) detalle,
    required Entradas Function(T) alElegir,
  }) => _Fija(
    titulo: titulo,
    valor: nombre(actual),
    alTocar: () async {
      final nuevo = await elegir<T>(
        context,
        titulo: titulo,
        opciones: opciones,
        actual: actual,
        nombre: nombre,
        detalle: detalle,
      );
      if (nuevo != null) alCambiar(alElegir(nuevo));
    },
  );

  Widget _segmentos<T>(
    String titulo,
    List<T> valores,
    T actual,
    String Function(T) nombre,
    ValueChanged<T> alElegir,
  ) => Builder(
    builder: (context) => Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(titulo, style: context.textos.labelSmall),
        ),
        Expanded(
          child: SegmentedButton<T>(
            showSelectedIcon: false,
            segments: [
              for (final v in valores)
                ButtonSegment(value: v, label: Text(nombre(v))),
            ],
            selected: {actual},
            onSelectionChanged: (s) => alElegir(s.first),
          ),
        ),
      ],
    ),
  );
}

class _Fija extends StatelessWidget {
  const _Fija({required this.titulo, required this.valor, this.alTocar});
  final String titulo;
  final String valor;

  /// Nulo cuando no hay nada que elegir.
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: alTocar,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(titulo, style: context.textos.labelSmall),
                Text(valor, style: context.textos.titleMedium),
              ],
            ),
          ),
          if (alTocar != null)
            Icon(Icons.expand_more, color: context.colores.tenue),
        ],
      ),
    ),
  );
}

/// Explica el riesgo y propone una salida; no cambia nada por su cuenta.
class _Aviso extends StatelessWidget {
  const _Aviso(this.e, this.p, this.alCambiar);
  final Entradas e;
  final Preparacion p;
  final ValueChanged<Entradas> alCambiar;

  @override
  Widget build(BuildContext context) {
    final atasca =
        !e.metodo.esInmersion && e.molienda.masFinaQue(e.moliendaSugerida.$1);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 22,
                color: context.colores.error,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(p.aviso!, style: context.textos.bodyMedium)),
            ],
          ),
          if (atasca)
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Wrap(
                children: [
                  if (e.puedeBypass && !e.usaBypass)
                    TextButton(
                      onPressed: () => alCambiar(e.copyWith(usaBypass: true)),
                      child: const Text('Activar bypass'),
                    ),
                  if (e.vertido != TipoVertido.unico)
                    TextButton(
                      onPressed: () =>
                          alCambiar(e.copyWith(vertido: TipoVertido.unico)),
                      child: const Text('Usar vertido único'),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Opciones extends StatelessWidget {
  const _Opciones(this.e, this.p, this.alCambiar);
  final Entradas e;
  final Preparacion p;
  final ValueChanged<Entradas> alCambiar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Ajustes', style: context.textos.titleLarge),
      const SizedBox(height: 10),
      Panel(
        child: Column(
          children: [
            SwitchListTile(
              title: Text('Bypass', style: context.textos.titleSmall),
              subtitle: Text(
                e.metodo.esInmersion
                    ? 'No aplica en inmersión'
                    : 'Parte del agua va directo a la jarra',
                style: context.textos.bodySmall,
              ),
              value: e.bypassActivo,
              onChanged: e.puedeBypass
                  ? (v) => alCambiar(e.copyWith(usaBypass: v))
                  : null,
            ),
            const Divider(),
            SwitchListTile(
              title: Text('Café ya molido', style: context.textos.titleSmall),
              subtitle: Text(
                'No sugiere cambiar la molienda',
                style: context.textos.bodySmall,
              ),
              value: e.yaMolido,
              onChanged: (v) => alCambiar(e.copyWith(yaMolido: v)),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      if (e.bypassActivo) ...[
        Selector(
          etiqueta: 'Ratio de cama (agua que pasa por el café)',
          texto: '1:${num1(e.ratioCama)}',
          valor: e.ratioCama,
          paso: 0.5,
          min: Entradas.ratioMin,
          max: e.ratio - 0.5,
          alCambiar: (v) => alCambiar(e.copyWith(ratioCama: v)),
        ),
        const SizedBox(height: 10),
      ],
      Selector(
        etiqueta: 'Temperatura',
        texto: '${p.temperatura} °C',
        valor: p.temperatura.toDouble(),
        paso: 2,
        min: (p.temperatura - e.ajusteTemperatura - 6).toDouble(),
        max: (p.temperatura - e.ajusteTemperatura + 6).toDouble(),
        alCambiar: (v) => alCambiar(
          e.copyWith(
            ajusteTemperatura: e.ajusteTemperatura + v.round() - p.temperatura,
          ),
        ),
      ),
    ],
  );
}
