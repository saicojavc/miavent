/// Normalizador de cadenas para nombres de venues y títulos de eventos
class TextNormalizer {
  static const Set<String> _venueStopWords = {
    'suite',
    'ste',
    'floor',
    'fl',
    'inc',
    'llc',
    'corp',
    'co',
    'ltd',
    'the',
    'and',
    'at',
    'in',
  };

  static const List<String> _promoNoiseSuffixes = [
    'free admission',
    'free entry',
    'free event',
    'tickets available',
    'rsvp required',
    'free',
  ];

  /// Normaliza texto: minúsculas, sin acentos/diacríticos y sin puntuación excesiva
  static String normalize(String text) {
    if (text.isEmpty) return '';

    String cleaned = text.toLowerCase().trim();
    cleaned = removeDiacritics(cleaned);
    // Reemplaza puntuación y caracteres especiales con espacios
    cleaned = cleaned.replaceAll(RegExp(r'[^\w\s]'), ' ');
    // Colapsa múltiples espacios
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();

    return cleaned;
  }

  /// Limpia títulos de eventos eliminando coletillas promocionales comunes (ej. "free admission")
  static String normalizeTitle(String title) {
    String normalized = normalize(title);
    for (final suffix in _promoNoiseSuffixes) {
      if (normalized.endsWith(suffix)) {
        normalized = normalized.substring(0, normalized.length - suffix.length).trim();
      }
    }
    return normalized;
  }

  /// Limpieza especializada para nombres de lugares (venues) eliminando sufijos corporativos
  static String normalizeVenue(String venue) {
    String normalized = normalize(venue);
    List<String> words = normalized.split(' ');
    List<String> filtered = words.where((w) => !_venueStopWords.contains(w)).toList();
    return filtered.join(' ');
  }

  /// Elimina diacríticos comunes del español e inglés
  static String removeDiacritics(String str) {
    const withDia = 'ÀÁÂÃÄÅàáâãäåÒÓÔÕÖØòóôõöøÈÉÊËèéêëÌÍÎÏìíîïÙÚÛÜùúûüÑñÇç';
    const withoutDia = 'AAAAAAaaaaaaOOOOOOooooooEEEEeeeeIIIIiiiiUUUUuuuuNnCc';

    String result = str;
    for (int i = 0; i < withDia.length; i++) {
      result = result.replaceAll(withDia[i], withoutDia[i]);
    }
    return result;
  }
}
