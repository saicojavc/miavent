import 'package:miavent/core/geo/geohash.dart';
import 'package:miavent/core/utils/fuzzy_matcher.dart';
import '../entities/event.dart';

/// Motor de deduplicación determinista para eventos agregados de Eventbrite, Luma y Meetup
class DeduplicationEngine {
  /// Umbral para considerar que dos eventos son idénticos y fusionarlos (> 80%)
  static const double mergeThreshold = 0.80;

  /// Zona gris para enviar a cola de revisión manual (70% - 80%)
  static const double reviewThreshold = 0.70;

  /// Tolerancia temporal máxima entre eventos en el mismo lugar (2 horas)
  static const Duration maxTimeDifference = Duration(hours: 2);

  /// Distancia máxima en metros para considerar que dos eventos ocurren en el mismo venue
  static const double maxVenueDistanceMeters = 200.0;

  /// Prioridad de fuentes canónicas: Eventbrite > Luma > Meetup > Manual
  static int _sourcePriority(EventSource source) {
    switch (source) {
      case EventSource.eventbrite:
        return 4;
      case EventSource.luma:
        return 3;
      case EventSource.meetup:
        return 2;
      case EventSource.manual:
        return 1;
    }
  }

  /// Ejecuta el proceso de deduplicación sobre un lote de eventos
  static List<Event> deduplicate(List<Event> incoming) {
    if (incoming.length <= 1) return List.from(incoming);

    List<Event> deduplicated = [];

    for (final candidate in incoming) {
      bool merged = false;

      for (int i = 0; i < deduplicated.length; i++) {
        final existing = deduplicated[i];

        if (_areCandidates(existing, candidate)) {
          double similarity = FuzzyMatcher.combinedTitleSimilarity(
            existing.title,
            candidate.title,
          );

          if (similarity >= mergeThreshold) {
            // Fusión canónica
            deduplicated[i] = _mergeEvents(existing, candidate, similarity);
            merged = true;
            break;
          } else if (similarity >= reviewThreshold) {
            // Zona gris: se añade pero marcado como pendiente de revisión
            deduplicated[i] = existing.copyWith(
              reviewStatus: ReviewStatus.pendingReview,
            );
          }
        }
      }

      if (!merged) {
        deduplicated.add(candidate);
      }
    }

    return deduplicated;
  }

  /// Verifica si dos eventos comparten proximidad espacial (geohash 7 o < 200m) y temporal (+/- 2h)
  static bool _areCandidates(Event a, Event b) {
    // 1. Verificación temporal
    Duration diff = a.startTime.difference(b.startTime).abs();
    if (diff > maxTimeDifference) return false;

    // 2. Verificación espacial: coincidencia de geohash (precisión 7) o distancia euclidiana < 200m
    if (a.venue.geohash == b.venue.geohash) {
      return true;
    }

    double distMeters = Geohash.distanceInMeters(
      a.venue.latitude,
      a.venue.longitude,
      b.venue.latitude,
      b.venue.longitude,
    );

    return distMeters <= maxVenueDistanceMeters;
  }

  /// Fusiona dos eventos coincidentes, conservando la fuente de mayor prioridad como canónica
  static Event _mergeEvents(Event existing, Event incoming, double similarity) {
    Event canonical;
    Event secondary;

    if (_sourcePriority(incoming.canonicalSource) >
        _sourcePriority(existing.canonicalSource)) {
      canonical = incoming;
      secondary = existing;
    } else {
      canonical = existing;
      secondary = incoming;
    }

    List<AlternateSource> updatedAlternates = List.from(canonical.alternateSources);

    // Añade la fuente secundaria a la lista de fuentes alternativas
    updatedAlternates.add(
      AlternateSource(
        source: secondary.canonicalSource,
        url: secondary.sourceUrl,
        originalTitle: secondary.title,
        matchScore: similarity,
      ),
    );

    // Conserva también las fuentes alternativas previas de la secundaria
    for (final alt in secondary.alternateSources) {
      if (!updatedAlternates.any((a) => a.url == alt.url)) {
        updatedAlternates.add(alt);
      }
    }

    return canonical.copyWith(
      alternateSources: updatedAlternates,
      reviewStatus: ReviewStatus.approved,
    );
  }
}
