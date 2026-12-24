import '../calculo/entradas.dart';
import '../calculo/metodos.dart';

/// Cómo quedó la taza.
enum Resultado {
  bien('Quedó bien'),
  amargo('Amargo o áspero'),
  acido('Ácido o corto'),
  aguado('Aguado'),
  fuerte('Muy fuerte'),
  atascado('Se atascó');

  const Resultado(this.etiqueta);
  final String etiqueta;
}

/// Un único cambio para la próxima preparación.
class Sugerencia {
  const Sugerencia(this.texto, this.entradas);
  final String texto;
  final Entradas entradas;
}

/// Cambios posibles en orden de prioridad. Cada uno se prueba por separado.
List<Sugerencia> sugerir(Resultado resultado, Entradas e) =>
    switch (resultado) {
      Resultado.bien => <Sugerencia?>[],
      Resultado.amargo => [_moler(e, 1), _temperatura(e, -2), _vertidos(e, -1)],
      Resultado.acido => [_moler(e, -1), _temperatura(e, 2), _vertidos(e, 1)],
      Resultado.aguado => [_ratio(e, -1), _moler(e, -1)],
      Resultado.fuerte => [_ratio(e, 1)],
      Resultado.atascado => [_moler(e, 1), _bypass(e), _unico(e)],
    }.nonNulls.toList();

Sugerencia? _moler(Entradas e, int paso) {
  final nueva = _vecino(Molienda.values, e.molienda, paso);
  if (e.yaMolido || nueva == null) return null;
  return Sugerencia(
    'Muele ${paso > 0 ? 'más grueso' : 'más fino'}: '
    '${nueva.etiqueta.toLowerCase()}',
    e.copyWith(molienda: nueva),
  );
}

Sugerencia? _temperatura(Entradas e, int grados) {
  final nuevo = e.ajusteTemperatura + grados;
  if (nuevo.abs() > Entradas.ajusteTemperaturaMax) return null;
  return Sugerencia(
    '${grados > 0 ? 'Sube' : 'Baja'} el agua ${grados.abs()} °C',
    e.copyWith(ajusteTemperatura: nuevo),
  );
}

/// Un punto de ratio, manteniendo el mismo café.
Sugerencia? _ratio(Entradas e, int puntos) {
  final nuevo = e.ratio + puntos;
  if (nuevo < Entradas.ratioMin || nuevo > Entradas.ratioMax) return null;
  return Sugerencia(
    'Usa ${puntos > 0 ? 'más' : 'menos'} agua: ratio 1:${_corto(nuevo)}',
    e.copyWith(ratio: nuevo),
  );
}

const _deMenosAMas = [TipoVertido.unico, TipoVertido.tres, TipoVertido.pulsos];

Sugerencia? _vertidos(Entradas e, int paso) {
  if (e.metodo.esInmersion) return null;
  final cuantos = paso > 0 ? 'Más' : 'Menos';
  if (e.usaCuatroSeis) {
    final f = _vecino(Fuerza.values, e.fuerza, paso);
    return f == null
        ? null
        : Sugerencia(
            '$cuantos vertidos: 4:6 con fuerza ${f.etiqueta.toLowerCase()}',
            e.copyWith(fuerza: f),
          );
  }
  final desde = e.vertido == TipoVertido.bloomLargo
      ? TipoVertido.tres
      : e.vertido;
  final v = _vecino(_deMenosAMas, desde, paso);
  return v == null
      ? null
      : Sugerencia(
          '$cuantos vertidos: ${v.etiqueta.toLowerCase()}',
          e.copyWith(vertido: v),
        );
}

Sugerencia? _bypass(Entradas e) => e.puedeBypass && !e.usaBypass
    ? Sugerencia('Activa el bypass', e.copyWith(usaBypass: true))
    : null;

Sugerencia? _unico(Entradas e) =>
    e.metodo.esInmersion || e.vertido == TipoVertido.unico
    ? null
    : Sugerencia(
        'Usa un único vertido continuo',
        e.copyWith(vertido: TipoVertido.unico),
      );

T? _vecino<T>(List<T> valores, T actual, int paso) {
  final i = valores.indexOf(actual) + paso;
  return i < 0 || i >= valores.length ? null : valores[i];
}

String _corto(double x) =>
    x == x.roundToDouble() ? '${x.toInt()}' : x.toStringAsFixed(1);
