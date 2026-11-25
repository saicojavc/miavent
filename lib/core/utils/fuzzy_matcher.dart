import 'dart:math' as math;
import 'text_normalizer.dart';

/// Algoritmos deterministas de similitud difusa (Levenshtein, Jaccard y Token Overlap)
class FuzzyMatcher {
  /// Ratio de Levenshtein normalizado entre 0.0 y 1.0
  static double levenshteinRatio(String s1, String s2) {
    String n1 = TextNormalizer.normalizeTitle(s1);
    String n2 = TextNormalizer.normalizeTitle(s2);

    if (n1 == n2) return 1.0;
    if (n1.isEmpty || n2.isEmpty) return 0.0;

    int distance = _levenshteinDistance(n1, n2);
    int maxLen = math.max(n1.length, n2.length);

    return 1.0 - (distance / maxLen);
  }

  /// Similitud de Jaccard sobre conjuntos de palabras
  static double jaccardWordSimilarity(String s1, String s2) {
    String n1 = TextNormalizer.normalizeTitle(s1);
    String n2 = TextNormalizer.normalizeTitle(s2);

    Set<String> words1 = n1.split(' ').where((w) => w.isNotEmpty).toSet();
    Set<String> words2 = n2.split(' ').where((w) => w.isNotEmpty).toSet();

    if (words1.isEmpty && words2.isEmpty) return 1.0;
    if (words1.isEmpty || words2.isEmpty) return 0.0;

    int intersection = words1.intersection(words2).length;
    int union = words1.union(words2).length;

    return intersection / union;
  }

  /// Ratio de contención/solapamiento (proporción del título más corto contenido en el más largo)
  static double tokenOverlapRatio(String s1, String s2) {
    String n1 = TextNormalizer.normalizeTitle(s1);
    String n2 = TextNormalizer.normalizeTitle(s2);

    Set<String> words1 = n1.split(' ').where((w) => w.isNotEmpty).toSet();
    Set<String> words2 = n2.split(' ').where((w) => w.isNotEmpty).toSet();

    if (words1.isEmpty || words2.isEmpty) return 0.0;

    int intersection = words1.intersection(words2).length;
    int minLength = math.min(words1.length, words2.length);

    return intersection / minLength;
  }

  /// Similitud combinada: pondera Levenshtein, Jaccard y solapamiento de tokens
  static double combinedTitleSimilarity(String s1, String s2) {
    double lev = levenshteinRatio(s1, s2);
    double jac = jaccardWordSimilarity(s1, s2);
    double overlap = tokenOverlapRatio(s1, s2);

    // Si hay un solapamiento muy alto de palabras clave (ej. 90%+), el score sube
    double base = (lev * 0.4) + (jac * 0.3) + (overlap * 0.3);
    return math.min(1.0, math.max(base, (lev + overlap) / 2));
  }

  static int _levenshteinDistance(String s1, String s2) {
    List<int> v0 = List<int>.filled(s2.length + 1, 0);
    List<int> v1 = List<int>.filled(s2.length + 1, 0);

    for (int i = 0; i <= s2.length; i++) {
      v0[i] = i;
    }

    for (int i = 0; i < s1.length; i++) {
      v1[0] = i + 1;

      for (int j = 0; j < s2.length; j++) {
        int cost = (s1[i] == s2[j]) ? 0 : 1;
        v1[j + 1] = math.min(
          v1[j] + 1,
          math.min(v0[j + 1] + 1, v0[j] + cost),
        );
      }

      for (int j = 0; j <= s2.length; j++) {
        v0[j] = v1[j];
      }
    }

    return v0[s2.length];
  }
}
