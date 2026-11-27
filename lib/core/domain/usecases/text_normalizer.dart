class TextNormalizer {
  /// Remueve tildes, minúsculas, caracteres especiales y palabras vacías comunes
  static String clean(String input) {
    if (input.trim().isEmpty) return '';

    String text = input.toLowerCase();

    // 1. Sustitución de tildes y diacríticos en español
    const withAccents = 'áéíóúüñàèìòùäëïöü';
    const withoutAccents = 'aeiouunaeiouaeiou';

    for (int i = 0; i < withAccents.length; i++) {
      text = text.replaceAll(withAccents[i], withoutAccents[i]);
    }

    // 2. Remover puntuación y caracteres no alfanuméricos (mantener espacios)
    text = text.replaceAll(RegExp(r'[^a-z0-9\s]'), ' ');

    // 3. Normalizar espacios múltiples
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();

    // 4. Remover stopwords comunitarias frecuentes en Miami
    const stopWords = {
      'en', 'de', 'del', 'la', 'el', 'los', 'las', 'un', 'una', 'y', 'o',
      'miami', 'beach', 'fl', 'florida', 'south', 'north', 'free', 'gratis',
      'the', 'at', 'with', 'for', 'of', 'and'
    };

    final words = text.split(' ').where((w) => w.length > 1 && !stopWords.contains(w)).toList();

    return words.join(' ');
  }
}
