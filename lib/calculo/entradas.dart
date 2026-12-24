import 'dart:math';

import 'metodos.dart';
import 'plan.dart';

/// Gramos de agua que retiene cada gramo de café.
const retencion = 2.0;

/// Lo que elige la persona. Inmutable y siempre dentro de los límites.
class Entradas {
  Entradas({
    this.porTazas = false,
    double gramos = 20,
    int tazas = 2,
    int mlPorTaza = 150,
    double ratio = 16,
    this.metodo = Metodo.v60x02,
    this.molienda = Molienda.media,
    this.yaMolido = false,
    this.tueste = Tueste.medio,
    int ajusteTemperatura = 0,
    this.vertido = TipoVertido.tres,
    this.sabor = Sabor.neutro,
    this.fuerza = Fuerza.fuerte,
    this.usaBypass = false,
    this._ratioCama,
    this.plan,
  }) : gramos = _medio(gramos.clamp(gramosMin, gramosMax)),
       tazas = tazas.clamp(1, tazasMax),
       mlPorTaza = mlPorTaza.clamp(mlMin, mlMax),
       ratio = _medio(ratio.clamp(ratioMin, ratioMax)),
       ajusteTemperatura = ajusteTemperatura.clamp(
         -ajusteTemperaturaMax,
         ajusteTemperaturaMax,
       );

  /// Lee datos guardados. Lo desconocido o dañado vuelve al valor por defecto.
  factory Entradas.fromJson(Map<String, Object?> j) {
    final d = Entradas();
    double n(String k, double x) =>
        j[k] is num && (j[k]! as num).isFinite ? (j[k]! as num).toDouble() : x;
    bool b(String k) => j[k] == true;
    T e<T extends Enum>(String k, List<T> v, T x) =>
        v.where((o) => o.name == j[k]).firstOrNull ?? x;
    return Entradas(
      porTazas: b('porTazas'),
      gramos: n('gramos', d.gramos),
      tazas: n('tazas', d.tazas.toDouble()).round(),
      mlPorTaza: n('mlPorTaza', d.mlPorTaza.toDouble()).round(),
      ratio: n('ratio', d.ratio),
      metodo: e('metodo', Metodo.values, d.metodo),
      molienda: e('molienda', Molienda.values, d.molienda),
      yaMolido: b('yaMolido'),
      tueste: e('tueste', Tueste.values, d.tueste),
      ajusteTemperatura: n('ajusteTemperatura', 0).round(),
      vertido: e('vertido', TipoVertido.values, d.vertido),
      sabor: e('sabor', Sabor.values, d.sabor),
      fuerza: e('fuerza', Fuerza.values, d.fuerza),
      usaBypass: b('usaBypass'),
      ratioCama: j['ratioCama'] is num ? n('ratioCama', d.ratio) : null,
      plan: Plan.fromJson(j['plan']),
    );
  }

  static const gramosMin = 5.0, gramosMax = 150.0;
  static const ratioMin = 10.0, ratioMax = 20.0;
  static const tazasMax = 12, mlMin = 50, mlMax = 500;
  static const ajusteTemperaturaMax = 6;

  final bool porTazas;
  final double gramos;
  final int tazas;
  final int mlPorTaza;
  final double ratio;
  final Metodo metodo;
  final Molienda molienda;

  /// El café se compró molido: no tiene sentido sugerir otra molienda.
  final bool yaMolido;
  final Tueste tueste;
  final int ajusteTemperatura;

  /// Solo aplica a los conos; se recuerda aunque se elija inmersión.
  final TipoVertido vertido;
  final Sabor sabor;
  final Fuerza fuerza;
  final bool usaBypass;
  final double? _ratioCama;

  /// Vertidos modificados a mano. Nulo cuando se usan los sugeridos.
  final Plan? plan;

  /// Mismas entradas con otro plan; nulo vuelve a lo sugerido.
  Entradas conPlan(Plan? nuevo) =>
      Entradas.fromJson({...toJson(), 'plan': nuevo?.toJson()});

  /// Café total. Por tazas se redondea hacia arriba a medio gramo.
  double get cafe => porTazas
      ? (tazas * mlPorTaza / (ratio - retencion) * 2).ceil() / 2
      : gramos;

  /// El bypass necesita que quede agua por fuera de la cama.
  bool get puedeBypass => !metodo.esInmersion && ratio > ratioMin;
  bool get bypassActivo => usaBypass && puedeBypass;

  /// Ratio del agua que atraviesa el café. Sin bypass, es el ratio final.
  double get ratioCama => bypassActivo
      ? _medio((_ratioCama ?? ratio - 2).clamp(ratioMin, ratio - 0.5))
      : ratio;

  bool get usaCuatroSeis =>
      !metodo.esInmersion && vertido == TipoVertido.cuatroSeis;

  /// Moliendas sugeridas, de la más fina a la más gruesa.
  (Molienda, Molienda) get moliendaSugerida => usaCuatroSeis
      ? (Molienda.mediaGruesa, Molienda.mediaGruesa)
      : (metodo.moliendaMin, metodo.moliendaMax);

  Entradas copyWith({
    bool? porTazas,
    double? gramos,
    int? tazas,
    int? mlPorTaza,
    double? ratio,
    Metodo? metodo,
    Molienda? molienda,
    bool? yaMolido,
    Tueste? tueste,
    int? ajusteTemperatura,
    TipoVertido? vertido,
    Sabor? sabor,
    Fuerza? fuerza,
    bool? usaBypass,
    double? ratioCama,
  }) => Entradas(
    porTazas: porTazas ?? this.porTazas,
    gramos: gramos ?? this.gramos,
    tazas: tazas ?? this.tazas,
    mlPorTaza: mlPorTaza ?? this.mlPorTaza,
    ratio: ratio ?? this.ratio,
    metodo: metodo ?? this.metodo,
    molienda: molienda ?? this.molienda,
    yaMolido: yaMolido ?? this.yaMolido,
    tueste: tueste ?? this.tueste,
    ajusteTemperatura: ajusteTemperatura ?? this.ajusteTemperatura,
    vertido: vertido ?? this.vertido,
    sabor: sabor ?? this.sabor,
    fuerza: fuerza ?? this.fuerza,
    usaBypass: usaBypass ?? this.usaBypass,
    // Al cambiar el ratio final, la cama vuelve a su valor sugerido.
    ratioCama: ratioCama ?? (ratio == null ? _ratioCama : null),
    // Un plan solo sirve para la secuencia de pasos en la que se hizo.
    plan: _mismosPasos(metodo, vertido, sabor, fuerza) ? plan : null,
  );

  bool _mismosPasos(Metodo? m, TipoVertido? v, Sabor? s, Fuerza? f) {
    final mismoMetodo =
        m == null || m == metodo || !m.esInmersion && !metodo.esInmersion;
    return mismoMetodo &&
        (v ?? vertido) == vertido &&
        (s ?? sabor) == sabor &&
        (f ?? fuerza) == fuerza;
  }

  Map<String, Object?> toJson() => {
    'porTazas': porTazas,
    'gramos': gramos,
    'tazas': tazas,
    'mlPorTaza': mlPorTaza,
    'ratio': ratio,
    'metodo': metodo.name,
    'molienda': molienda.name,
    'yaMolido': yaMolido,
    'tueste': tueste.name,
    'ajusteTemperatura': ajusteTemperatura,
    'vertido': vertido.name,
    'sabor': sabor.name,
    'fuerza': fuerza.name,
    'usaBypass': usaBypass,
    'ratioCama': _ratioCama,
    'plan': plan?.toJson(),
  };

  static double _medio(num x) => (x * 2).round() / 2;

  /// Tandas iguales necesarias para no pasar los límites del equipo.
  int get tandas {
    final porDosis = (cafe / metodo.dosisMax).ceil();
    final agua = metodo.inmersion?.aguaMax;
    return agua == null
        ? porDosis
        : max(porDosis, (cafe * ratio / agua).ceil());
  }
}
