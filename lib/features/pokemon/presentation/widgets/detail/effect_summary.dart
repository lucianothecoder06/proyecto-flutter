/// Resumen del efecto de una habilidad para la ficha (RF-DET-03).
library;

/// Largo mínimo y máximo del resumen, en caracteres.
const effectSummaryMin = 140;
const effectSummaryMax = 160;

/// Deja [effect] en [effectSummaryMax] caracteres como mucho.
///
/// - Junta saltos de línea y espacios repetidos, que PokeAPI trae a menudo.
/// - Si ya cabe, se devuelve entero: no se rellena un texto corto.
/// - Si no cabe, corta al final de la última frase que termine entre
///   [effectSummaryMin] y [effectSummaryMax]; si no hay ninguna, en el
///   último espacio de ese tramo y añade `…`. Así nunca parte una palabra.
String summarizeEffect(String effect) {
  final text = effect.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (text.length <= effectSummaryMax) return text;

  // Fin de frase: el punto cuenta en el resumen, por eso `i + 1 <= max`.
  for (var i = effectSummaryMax - 1; i >= effectSummaryMin - 1; i--) {
    if (text[i] == '.' && text[i + 1] == ' ') return text.substring(0, i + 1);
  }

  // Corte por palabra, dejando un carácter para `…`.
  final space = text.lastIndexOf(' ', effectSummaryMax - 1);
  final end = space >= effectSummaryMin - 1 ? space : effectSummaryMax - 1;
  return '${text.substring(0, end).trimRight()}…';
}
