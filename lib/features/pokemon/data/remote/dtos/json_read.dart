/// Lectura tipada del JSON de PokeAPI, compartida por todos los DTOs.
///
/// Si un campo falta o tiene otro tipo se lanza [FormatException] con el
/// nombre del campo; la fuente remota lo traduce a `ParsingFailure`.
library;

/// Campo obligatorio [key] de [json] con tipo [T].
T readField<T>(Map<String, dynamic> json, String key) =>
    castField<T>(json[key], key);

/// Campo opcional: `null` si falta o llega `null`; si llega con otro tipo,
/// también es un error de formato.
T? readOptional<T>(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value == null ? null : castField<T>(value, key);
}

/// Lista de objetos [key] convertidos con [fromJson].
List<T> readList<T>(
  Map<String, dynamic> json,
  String key,
  T Function(Map<String, dynamic> item) fromJson,
) => [
  for (final item in readField<List<dynamic>>(json, key))
    fromJson(castField<Map<String, dynamic>>(item, '$key[]')),
];

/// Objeto anidado opcional con un solo campo `name` (ítems, lugares…).
/// Devuelve el nombre o `null` si no hay objeto.
String? readName(Map<String, dynamic> json, String key) {
  final object = readOptional<Map<String, dynamic>>(json, key);
  return object == null ? null : readField<String>(object, 'name');
}

T castField<T>(Object? value, String field) {
  if (value is T) return value;
  throw FormatException(
    'Campo "$field": se esperaba $T y llegó ${value.runtimeType}',
  );
}
