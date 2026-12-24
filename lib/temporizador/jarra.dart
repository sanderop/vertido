import 'package:material_ui/material_ui.dart';

import '../comun/tema.dart';

/// La pantalla es la jarra: el café sube con lo que debe marcar la báscula.
/// El contenido se pinta dos veces, una por color, cortadas en el nivel.
class Jarra extends StatelessWidget {
  const Jarra({
    super.key,
    required this.nivel,
    required this.marcas,
    required this.contenido,
  });

  /// De 0 a 1.
  final double nivel;

  /// Altura (de 0 a 1) y texto de cada meta de la báscula.
  final List<(double, String)> marcas;
  final Widget Function(Color tinta) contenido;

  /// Espacio libre arriba para que el último nivel no toque el borde.
  static const _tope = 0.94;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return LayoutBuilder(
      builder: (context, espacio) {
        final alto = espacio.maxHeight;
        final superficie = alto * (1 - nivel * _tope);
        Widget capa(Color tinta) => Stack(
          fit: StackFit.expand,
          children: [
            for (final (altura, texto) in marcas)
              Positioned(
                right: 0,
                top: alto * (1 - altura * _tope),
                child: _Marca(texto, tinta),
              ),
            contenido(tinta),
          ],
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            capa(c.tinta),
            ClipRect(
              clipper: _Bajo(superficie),
              child: ColoredBox(
                color: c.cafe,
                child: ExcludeSemantics(child: capa(Colors.white)),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Marca extends StatelessWidget {
  const _Marca(this.texto, this.tinta);
  final String texto;
  final Color tinta;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(width: 44, height: 2, color: tinta),
        Padding(
          padding: const EdgeInsets.only(right: 10, top: 2),
          child: Text(
            texto,
            style: context.textos.labelMedium?.copyWith(color: tinta),
          ),
        ),
      ],
    ),
  );
}

class _Bajo extends CustomClipper<Rect> {
  const _Bajo(this.y);
  final double y;

  @override
  Rect getClip(Size s) => Rect.fromLTRB(0, y, s.width, s.height);

  @override
  bool shouldReclip(_Bajo viejo) => viejo.y != y;
}
