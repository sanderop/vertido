/// Catálogo de equipos, moliendas, tuestes y tipos de vertido.
/// Es la única fuente de estos valores: ajustarlos aquí basta.
library;

enum Molienda {
  fina('Fina'),
  mediaFina('Media-fina'),
  media('Media'),
  mediaGruesa('Media-gruesa'),
  gruesa('Gruesa');

  const Molienda(this.etiqueta);
  final String etiqueta;

  bool masFinaQue(Molienda otra) => index < otra.index;
}

enum Tueste {
  claro('Claro', 94),
  medio('Medio', 92),
  oscuro('Oscuro', 87);

  const Tueste(this.etiqueta, this.temperatura);
  final String etiqueta;
  final int temperatura;
}

/// Espera de un método de inmersión y cómo termina.
class Inmersion {
  const Inmersion({
    required this.espera,
    required this.cierre,
    required this.drenaje,
    required this.aguaMax,
  });

  /// Segundos con el agua en contacto antes de filtrar.
  final int espera;

  /// Acción que inicia el filtrado.
  final String cierre;
  final int drenaje;

  /// Gramos de agua que caben sin rebosar.
  final int aguaMax;
}

enum Metodo {
  v60x01('V60 01', 20, Molienda.mediaFina, Molienda.mediaFina),
  v60x02('V60 02', 36, Molienda.mediaFina, Molienda.media),
  origamiS('Origami S', 20, Molienda.mediaFina, Molienda.mediaFina),
  origamiM('Origami M', 36, Molienda.mediaFina, Molienda.media),
  kalita155('Kalita 155', 20, Molienda.media, Molienda.media),
  kalita185('Kalita 185', 36, Molienda.media, Molienda.media),
  chemex('Chemex 6 tazas', 50, Molienda.mediaGruesa, Molienda.mediaGruesa),
  clever(
    'Clever',
    25,
    Molienda.media,
    Molienda.media,
    Inmersion(
      espera: 180,
      cierre: 'Ponla sobre la jarra',
      drenaje: 60,
      aguaMax: 450,
    ),
  ),
  switch02(
    'Hario Switch 02',
    15,
    Molienda.media,
    Molienda.media,
    Inmersion(
      espera: 120,
      cierre: 'Abre la válvula',
      drenaje: 60,
      aguaMax: 240,
    ),
  ),
  prensa(
    'Prensa francesa 1 L',
    60,
    Molienda.gruesa,
    Molienda.gruesa,
    Inmersion(espera: 240, cierre: 'Baja el émbolo', drenaje: 20, aguaMax: 900),
  );

  const Metodo(
    this.etiqueta,
    this.dosisMax,
    this.moliendaMin,
    this.moliendaMax, [
    this.inmersion,
  ]);

  final String etiqueta;

  /// Gramos de café por tanda. Estimación inicial, por validar con uso real.
  final int dosisMax;
  final Molienda moliendaMin;
  final Molienda moliendaMax;

  /// Nulo en los conos, donde el agua pasa de largo.
  final Inmersion? inmersion;

  bool get esInmersion => inmersion != null;
}

/// Formas de verter en un cono. Los métodos de inmersión no usan ninguna.
enum TipoVertido {
  tres('3 vertidos', 'Equilibrado'),
  cuatroSeis('4:6', 'Dulzor y fuerza ajustables'),
  unico('Único continuo', 'Limpio, con menos cuerpo'),
  pulsos('Pulsos cortos', 'Más intenso'),
  bloomLargo('Bloom largo', 'Más redondo');

  const TipoVertido(this.etiqueta, this.efecto);
  final String etiqueta;
  final String efecto;
}

/// Reparto del primer 40 % en el 4:6.
enum Sabor {
  dulce('Dulce', 0.4),
  neutro('Neutro', 0.5),
  acido('Ácido', 0.6);

  const Sabor(this.etiqueta, this.primerVertido);
  final String etiqueta;
  final double primerVertido;
}

/// Cantidad de vertidos del 60 % final en el 4:6.
enum Fuerza {
  suave('Suave', 1),
  media('Media', 2),
  fuerte('Fuerte', 3);

  const Fuerza(this.etiqueta, this.vertidos);
  final String etiqueta;
  final int vertidos;
}
