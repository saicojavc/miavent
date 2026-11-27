import 'dart:math';

class FuzzyMatcher {
  /// Calcula la distancia Jaro-Winkler entre dos cadenas de texto (rango 0.0 a 1.0)
  static double jaroWinklerDistance(String s1, String s2) {
    final double jaro = _jaroDistance(s1, s2);
    if (jaro < 0.7) return jaro;

    // Prefijo común hasta 4 caracteres (p = 0.1)
    int prefixLength = 0;
    final int maxPrefix = min(4, min(s1.length, s2.length));

    for (int i = 0; i < maxPrefix; i++) {
      if (s1[i] == s2[i]) {
        prefixLength++;
      } else {
        break;
      }
    }

    return jaro + (prefixLength * 0.1 * (1.0 - jaro));
  }

  static double _jaroDistance(String s1, String s2) {
    if (s1 == s2) return 1.0;
    if (s1.isEmpty || s2.isEmpty) return 0.0;

    final int matchDistance = (max(s1.length, s2.length) / 2).floor() - 1;

    final List<bool> s1Matches = List.filled(s1.length, false);
    final List<bool> s2Matches = List.filled(s2.length, false);

    int matches = 0;
    int transpositions = 0;

    for (int i = 0; i < s1.length; i++) {
      final int start = max(0, i - matchDistance);
      final int end = min(i + matchDistance + 1, s2.length);

      for (int j = start; j < end; j++) {
        if (s2Matches[j]) continue;
        if (s1[i] != s2[j]) continue;

        s1Matches[i] = true;
        s2Matches[j] = true;
        matches++;
        break;
      }
    }

    if (matches == 0) return 0.0;

    int k = 0;
    for (int i = 0; i < s1.length; i++) {
      if (!s1Matches[i]) continue;
      while (!s2Matches[k]) {
        k++;
      }
      if (s1[i] != s2[k]) transpositions++;
      k++;
    }

    final double m = matches.toDouble();
    return ((m / s1.length) + (m / s2.length) + ((m - (transpositions / 2)) / m)) / 3.0;
  }
}
