import 'package:flutter_test/flutter_test.dart';
import 'package:matcher/matcher.dart';
import 'package:miavent/core/utils/fuzzy_matcher.dart';
import 'package:miavent/core/utils/text_normalizer.dart';
import 'package:miavent/features/events/domain/entities/event.dart';
import 'package:miavent/features/events/domain/entities/venue.dart';
import 'package:miavent/features/events/domain/services/deduplication_engine.dart';

void main() {
  group('TextNormalizer & FuzzyMatcher', () {
    test('TextNormalizer cleans accents, punctuation, and lowercase', () {
      expect(
        TextNormalizer.normalize('¡Fiesta de la Música & Arte en Miami!'),
        equals('fiesta de la musica arte en miami'),
      );
    });

    test('TextNormalizer strips venue stop words', () {
      expect(
        TextNormalizer.normalizeVenue('The LAB Miami Coworking, LLC - Suite 400'),
        equals('lab miami coworking 400'),
      );
    });

    test('FuzzyMatcher matches very similar titles with high score > 0.80', () {
      String t1 = 'Kendall Community Farmers & Makers Market';
      String t2 = 'Kendall Community Farmers and Makers Market - Free Admission';

      double similarity = FuzzyMatcher.combinedTitleSimilarity(t1, t2);
      expect(similarity, greaterThan(0.80));
    });

    test('FuzzyMatcher distinguishes completely different titles', () {
      String t1 = 'Python Miami Devs Meetup';
      String t2 = 'Brickell Jazz Under the Stars';

      double similarity = FuzzyMatcher.combinedTitleSimilarity(t1, t2);
      expect(similarity, lessThan(0.40));
    });
  });

  group('DeduplicationEngine', () {
    final now = DateTime.now();

    final venueKendall = Venue(
      name: 'Indian Hammocks Park',
      address: '11395 SW 79th St, Miami, FL 33173',
      latitude: 25.6945,
      longitude: -80.3789,
    );

    test('merges matching events from Eventbrite and Luma preserving canonical source', () {
      final ev1 = Event(
        id: 'eb-01',
        title: 'Kendall Farmers & Makers Market',
        description: 'Mercado local en Kendall.',
        startTime: now.add(const Duration(hours: 3)),
        venue: venueKendall,
        canonicalSource: EventSource.eventbrite,
        sourceUrl: 'https://eventbrite.com/e/1',
      );

      final ev2 = Event(
        id: 'lu-01',
        title: 'Kendall Farmers and Makers Market',
        description: 'Farmers market in Kendall.',
        startTime: now.add(const Duration(hours: 3, minutes: 15)), // +/- 15 min
        venue: venueKendall,
        canonicalSource: EventSource.luma,
        sourceUrl: 'https://lu.ma/1',
      );

      final result = DeduplicationEngine.deduplicate([ev1, ev2]);

      expect(result.length, equals(1));
      // Eventbrite tiene mayor prioridad canónica que Luma
      expect(result.first.canonicalSource, equals(EventSource.eventbrite));
      expect(result.first.alternateSources.length, equals(1));
      expect(result.first.alternateSources.first.source, equals(EventSource.luma));
      expect(result.first.alternateSources.first.url, equals('https://lu.ma/1'));
    });

    test('does not merge events with time difference exceeding 2 hours', () {
      final ev1 = Event(
        id: 'eb-01',
        title: 'Kendall Farmers & Makers Market',
        description: 'Mañana por la mañana.',
        startTime: now.add(const Duration(hours: 3)),
        venue: venueKendall,
        canonicalSource: EventSource.eventbrite,
        sourceUrl: 'https://eventbrite.com/e/1',
      );

      final ev2 = Event(
        id: 'lu-01',
        title: 'Kendall Farmers and Makers Market',
        description: 'Tarde por la noche.',
        startTime: now.add(const Duration(hours: 8)), // 5 horas de diferencia
        venue: venueKendall,
        canonicalSource: EventSource.luma,
        sourceUrl: 'https://lu.ma/1',
      );

      final result = DeduplicationEngine.deduplicate([ev1, ev2]);
      expect(result.length, equals(2));
    });
  });
}
