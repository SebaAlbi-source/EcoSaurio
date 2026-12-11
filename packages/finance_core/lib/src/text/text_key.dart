/// Normalización de texto para comparar y buscar.
abstract final class TextKey {
  static const _accents = {
    'á': 'a',
    'à': 'a',
    'ä': 'a',
    'â': 'a',
    'é': 'e',
    'è': 'e',
    'ë': 'e',
    'ê': 'e',
    'í': 'i',
    'ì': 'i',
    'ï': 'i',
    'î': 'i',
    'ó': 'o',
    'ò': 'o',
    'ö': 'o',
    'ô': 'o',
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'û': 'u',
  };

  /// Sin espacios exteriores ni mayúsculas. Conserva tildes y ñ: "Café" y
  /// "cafe" son nombres distintos para guardar, pero ver [search].
  static String of(String raw) => raw.trim().toLowerCase();

  /// Para búsquedas: además quita tildes ("Almacén" encuentra "almacen").
  /// La ñ se conserva.
  static String search(String raw) {
    final lower = of(raw);
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_accents[char] ?? char);
    }
    return buffer.toString();
  }
}
