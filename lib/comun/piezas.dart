import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tema.dart';

/// Superficie con borde. Es el único contenedor de la app.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colores.superficie,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radio),
      side: BorderSide(color: context.colores.linea),
    ),
    clipBehavior: Clip.antiAlias,
    child: onTap == null ? child : InkWell(onTap: onTap, child: child),
  );
}

/// Valor con botones de menos y más. Mantener presionado repite;
/// tocar el valor permite escribirlo.
class Selector extends StatelessWidget {
  const Selector({
    super.key,
    required this.etiqueta,
    required this.texto,
    required this.valor,
    required this.paso,
    required this.min,
    required this.max,
    required this.alCambiar,
    this.contexto,
    this.escrito,
    this.leer = _leerNumero,
  });

  final String etiqueta;
  final String texto;
  final double valor;
  final double paso;
  final double min;
  final double max;
  final ValueChanged<double> alCambiar;

  /// Distingue selectores repetidos para el lector de pantalla.
  final String? contexto;

  /// Texto inicial al escribir, si no es el número tal cual.
  final String? escrito;
  final double? Function(String) leer;

  static double? _leerNumero(String t) =>
      double.tryParse(t.replaceAll(',', '.'));

  String get _nombre =>
      [etiqueta.toLowerCase(), ?contexto?.toLowerCase()].join(' de ');

  void _mover(int sentido) =>
      alCambiar((valor + paso * sentido).clamp(min, max));

  @override
  Widget build(BuildContext context) => Panel(
    child: Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Column(
        children: [
          Text(etiqueta, style: context.textos.labelSmall),
          Row(
            children: [
              _Boton(
                icono: Icons.remove,
                nombre: 'Menos $_nombre',
                accion: valor > min ? () => _mover(-1) : null,
              ),
              Expanded(
                child: Semantics(
                  button: true,
                  label: '$etiqueta: $texto. Tocar para escribir',
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(radio),
                    onTap: () async {
                      final nuevo = await _escribir(context);
                      if (nuevo != null) alCambiar(nuevo.clamp(min, max));
                    },
                    child: SizedBox(
                      height: 52,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          texto,
                          style: context.textos.headlineMedium,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _Boton(
                icono: Icons.add,
                nombre: 'Más $_nombre',
                accion: valor < max ? () => _mover(1) : null,
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Future<double?> _escribir(BuildContext context) async {
    final entero = valor == valor.roundToDouble();
    final texto = await pedirTexto(
      context,
      titulo: etiqueta,
      inicial: escrito ?? (entero ? '${valor.toInt()}' : '$valor'),
      numerico: true,
    );
    return texto == null ? null : leer(texto);
  }
}

class _Boton extends StatefulWidget {
  const _Boton({
    required this.icono,
    required this.nombre,
    required this.accion,
  });
  final IconData icono;
  final String nombre;
  final VoidCallback? accion;

  @override
  State<_Boton> createState() => _BotonState();
}

class _BotonState extends State<_Boton> {
  Timer? _repite;

  void _parar() {
    _repite?.cancel();
    _repite = null;
  }

  @override
  void dispose() {
    _parar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onLongPressStart: (_) => _repite = Timer.periodic(
      const Duration(milliseconds: 90),
      (_) => widget.accion == null ? _parar() : widget.accion!(),
    ),
    onLongPressEnd: (_) => _parar(),
    onLongPressCancel: _parar,
    child: IconButton(
      onPressed: widget.accion,
      icon: Icon(widget.icono, semanticLabel: widget.nombre),
      color: context.colores.acento,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    ),
  );
}

/// Diálogo con un campo. Devuelve nulo si se cancela.
Future<String?> pedirTexto(
  BuildContext context, {
  required String titulo,
  String inicial = '',
  bool numerico = false,
}) => showDialog<String>(
  context: context,
  builder: (_) =>
      _DialogoTexto(titulo: titulo, inicial: inicial, numerico: numerico),
);

class _DialogoTexto extends StatefulWidget {
  const _DialogoTexto({
    required this.titulo,
    required this.inicial,
    required this.numerico,
  });
  final String titulo;
  final String inicial;
  final bool numerico;

  @override
  State<_DialogoTexto> createState() => _DialogoTextoState();
}

class _DialogoTextoState extends State<_DialogoTexto> {
  late final _campo = TextEditingController(text: widget.inicial)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.inicial.length,
    );

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  void _aceptar() {
    final t = _campo.text.trim();
    if (t.isNotEmpty) Navigator.pop(context, t);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.titulo),
    content: TextField(
      controller: _campo,
      autofocus: true,
      maxLength: widget.numerico ? null : 40,
      style: context.textos.titleLarge,
      keyboardType: widget.numerico
          // El teclado numérico de muchos teléfonos no trae los dos puntos.
          ? widget.inicial.contains(':')
                ? TextInputType.datetime
                : const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      textCapitalization: TextCapitalization.sentences,
      inputFormatters: [
        if (widget.numerico)
          FilteringTextInputFormatter.allow(RegExp('[0-9.,:]')),
      ],
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _aceptar(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      TextButton(onPressed: _aceptar, child: const Text('Aceptar')),
    ],
  );
}

/// Hoja con opciones excluyentes. Devuelve la elegida, o nulo.
Future<T?> elegir<T>(
  BuildContext context, {
  required String titulo,
  required List<T> opciones,
  required T actual,
  required String Function(T) nombre,
  String? Function(T)? detalle,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => SafeArea(
    child: ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 12),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(margen, 0, margen, 8),
          child: Text(titulo, style: context.textos.titleLarge),
        ),
        for (final o in opciones)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: margen),
            selected: o == actual,
            title: Text(
              nombre(o),
              style: context.textos.bodyLarge?.copyWith(
                color: o == actual ? context.colores.acento : null,
              ),
            ),
            subtitle: switch (detalle?.call(o)) {
              final String d => Text(d, style: context.textos.bodySmall),
              null => null,
            },
            trailing: o == actual
                ? Icon(Icons.check, color: context.colores.acento)
                : null,
            onTap: () => Navigator.pop(context, o),
          ),
      ],
    ),
  ),
);

/// Pantalla sin datos todavía: dice cómo llenarla.
class Vacio extends StatelessWidget {
  const Vacio({super.key, required this.titulo, required this.ayuda});
  final String titulo;
  final String ayuda;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            titulo,
            style: context.textos.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            ayuda,
            style: context.textos.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
