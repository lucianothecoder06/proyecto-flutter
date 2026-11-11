/// Lee la cabecera `Retry-After` de un 429 o un 503 (RNF-RES-05).
///
/// Acepta las dos formas de RFC 9110 §10.2.3:
/// - segundos: `Retry-After: 120`
/// - fecha HTTP (IMF-fixdate): `Retry-After: Sun, 08 Nov 2026 10:00:00 GMT`
///
/// Una fecha ya pasada devuelve [Duration.zero]. Devuelve `null` si la
/// cabecera falta o no se entiende; quien llama usa entonces su backoff.
/// Los formatos obsoletos de fecha (RFC 850 y asctime) no se aceptan: los
/// servidores actuales no los mandan.
///
/// [now] se inyecta en pruebas para no depender del reloj.
Duration? parseRetryAfter(String? value, {DateTime? now}) {
  final text = value?.trim();
  if (text == null || text.isEmpty) return null;

  final seconds = int.tryParse(text);
  if (seconds != null) {
    return seconds < 0 ? null : Duration(seconds: seconds);
  }

  final date = _parseHttpDate(text);
  if (date == null) return null;
  final wait = date.difference((now ?? DateTime.now()).toUtc());
  return wait.isNegative ? Duration.zero : wait;
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

final _imfFixdate = RegExp(
  r'^(?:Mon|Tue|Wed|Thu|Fri|Sat|Sun), (\d{2}) ([A-Z][a-z]{2}) (\d{4}) '
  r'(\d{2}):(\d{2}):(\d{2}) GMT$',
);

/// `Sun, 06 Nov 1994 08:49:37 GMT` → [DateTime] en UTC. Sin `dart:io`
/// (`HttpDate`) para que también compile en web.
DateTime? _parseHttpDate(String text) {
  final match = _imfFixdate.firstMatch(text);
  if (match == null) return null;
  final month = _months.indexOf(match[2]!) + 1;
  if (month == 0) return null;
  int part(int i) => int.parse(match[i]!);
  return DateTime.utc(part(3), month, part(1), part(4), part(5), part(6));
}
