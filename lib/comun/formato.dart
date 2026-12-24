import '../calculo/entradas.dart';

/// 18 -> "18"; 18.5 -> "18.5".
String num1(double x) {
  final t = x.toStringAsFixed(1);
  return t.endsWith('.0') ? t.substring(0, t.length - 2) : t;
}

/// 95 -> "1:35".
String reloj(int segundos) =>
    '${segundos ~/ 60}:${(segundos % 60).toString().padLeft(2, '0')}';

/// "1:35" o "95" -> 95. Nulo si no se entiende.
double? leerReloj(String texto) {
  final m = RegExp(r'^(?:(\d{1,2}):)?(\d{1,3})$').firstMatch(texto.trim());
  if (m == null) return null;
  return int.parse(m[1] ?? '0') * 60.0 + int.parse(m[2]!);
}

const _meses = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun', //
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

/// "23 dic 2026, 5:07".
String fechaCorta(DateTime f) =>
    '${f.day} ${_meses[f.month - 1]} ${f.year}, '
    '${f.hour}:${f.minute.toString().padLeft(2, '0')}';

/// "30 g, 1:16, V60 02, 3 vertidos".
String resumen(Entradas e) => [
  '${num1(e.cafe)} g',
  '1:${num1(e.ratio)}',
  e.metodo.etiqueta,
  if (!e.metodo.esInmersion) e.vertido.etiqueta,
  if (e.bypassActivo) 'bypass',
  if (e.plan != null) 'vertidos propios',
].join(', ');
