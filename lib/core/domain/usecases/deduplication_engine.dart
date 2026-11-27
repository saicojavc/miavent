import '../entities/event.dart';
import 'fuzzy_matcher.dart';
import 'geohash.dart';
import 'text_normalizer.dart';

class DeduplicationEngine {
  /// Fusiona eventos duplicados cruzando título normalizado, proximidad geográfica y ventana de tiempo
  static List<Event> deduplicate(List<Event> events) {
    if (events.isEmpty) return [];

    final List<Event> canonicalEvents = [];

    for (final candidate in events) {
      bool merged = false;

      for (int i = 0; i < canonicalEvents.length; i++) {
        final existing = canonicalEvents[i];

        if (_areDuplicates(existing, candidate)) {
          canonicalEvents[i] = _mergeEvents(existing, candidate);
          merged = true;
          break;
        }
      }

      if (!merged) {
        canonicalEvents.add(candidate);
      }
    }

    return canonicalEvents;
  }

  static bool _areDuplicates(Event a, Event b) {
    // 1. Misma fuente e ID -> Duplicado exacto
    if (a.id == b.id) return true;

    // 2. Coincidencia de tiempo (mismo día y dentro de 3 horas de margen)
    final timeDiff = a.startTime.difference(b.startTime).inMinutes.abs();
    if (timeDiff > 180) return false;

    // 3. Proximidad geográfica (dentro de 0.5 millas / ~800m)
    final distance = Geohash.distanceInMiles(
      a.venue.latitude,
      a.venue.longitude,
      b.venue.latitude,
      b.venue.longitude,
    );
    if (distance > 0.5) return false;

    // 4. Similitud difusa de título normalizado (Jaro-Winkler >= 0.82)
    final titleA = TextNormalizer.clean(a.title);
    final titleB = TextNormalizer.clean(b.title);

    final score = FuzzyMatcher.jaroWinklerDistance(titleA, titleB);
    return score >= 0.82;
  }

  static Event _mergeEvents(Event primary, Event secondary) {
    final titleA = TextNormalizer.clean(primary.title);
    final titleB = TextNormalizer.clean(secondary.title);
    final matchScore = FuzzyMatcher.jaroWinklerDistance(titleA, titleB);

    final updatedAlternateSources = List<AlternateSourceMatch>.from(primary.alternateSources);

    // Añadir fuente secundaria si no existe
    if (!updatedAlternateSources.any((s) => s.source == secondary.canonicalSource && s.url == secondary.sourceUrl)) {
      updatedAlternateSources.add(
        AlternateSourceMatch(
          source: secondary.canonicalSource,
          originalTitle: secondary.title,
          url: secondary.sourceUrl,
          matchScore: matchScore,
        ),
      );
    }

    // Conservar la descripción más rica y detallada
    final richerDesc = primary.description.length >= secondary.description.length
        ? primary.description
        : secondary.description;

    return primary.copyWith(
      description: richerDesc,
      alternateSources: updatedAlternateSources,
    );
  }
}
