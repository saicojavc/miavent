import 'package:flutter_test/flutter_test.dart';
import 'package:miavent/core/geo/geohash.dart';
import 'package:miavent/core/utils/fuzzy_matcher.dart';
import 'package:miavent/core/utils/text_normalizer.dart';
import 'package:miavent/features/events/data/repositories/events_repository_impl.dart';
import 'package:miavent/features/events/domain/entities/event.dart';
import 'package:miavent/features/events/domain/entities/venue.dart';
import 'package:miavent/features/events/domain/services/deduplication_engine.dart';
import 'package:miavent/features/subscription/presentation/controllers/subscription_controller.dart';

void main() {
  group('Miavent Deterministic Verification Suite', () {
    test('[1/5] TextNormalizer & FuzzyMatcher', () {
      String norm = TextNormalizer.normalize('¡Fiesta de la Música & Arte en Miami!');
      expect(norm, equals('fiesta de la musica arte en miami'));

      String venueNorm = TextNormalizer.normalizeVenue('The LAB Miami Coworking, LLC - Suite 400');
      expect(venueNorm, equals('lab miami coworking 400'));

      double simHigh = FuzzyMatcher.combinedTitleSimilarity(
        'Kendall Community Farmers & Makers Market',
        'Kendall Community Farmers and Makers Market - Free Admission',
      );
      expect(simHigh, greaterThan(0.80));

      double simLow = FuzzyMatcher.combinedTitleSimilarity(
        'Python Miami Devs Meetup',
        'Brickell Jazz Under the Stars',
      );
      expect(simLow, lessThan(0.40));
    });

    test('[2/5] Geohash & Proximidad Haversine', () {
      String hash = Geohash.encode(25.6792, -80.3178, precision: 7);
      expect(hash.length, equals(7));
      expect(hash.startsWith('dhw'), isTrue);

      double dist = Geohash.distanceInMiles(25.6792, -80.3178, 25.7668, -80.1931);
      expect(dist, greaterThan(8.0));
      expect(dist, lessThan(12.0));
    });

    test('[3/5] DeduplicationEngine', () {
      final now = DateTime.now();
      final venueKendall = Venue(
        name: 'Indian Hammocks Park',
        address: '11395 SW 79th St, Miami, FL 33173',
        latitude: 25.6945,
        longitude: -80.3789,
      );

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
        startTime: now.add(const Duration(hours: 3, minutes: 15)),
        venue: venueKendall,
        canonicalSource: EventSource.luma,
        sourceUrl: 'https://lu.ma/1',
      );

      final dedupResult = DeduplicationEngine.deduplicate([ev1, ev2]);
      expect(dedupResult.length, equals(1));
      expect(dedupResult.first.canonicalSource, equals(EventSource.eventbrite));
      expect(dedupResult.first.alternateSources.length, equals(1));
      expect(dedupResult.first.alternateSources.first.source, equals(EventSource.luma));
      expect(dedupResult.first.alternateSources.first.url, equals('https://lu.ma/1'));
    });

    test('[4/5] EventsRepository con datos de Miami', () async {
      final repo = EventsRepositoryImpl();

      final events = await repo.getEvents(
        userLat: 25.7562,
        userLng: -80.3754,
        radiusMiles: null, // Todo Miami
        freeOnly: true,
      );
      expect(events.isNotEmpty, isTrue);
      for (final e in events) {
        expect(e.isFree, isTrue);
      }
    });

    test('[5/5] SubscriptionController', () async {
      final subCtrl = SubscriptionController();
      expect(SubscriptionController.isValidEmail('test@fiu.edu'), isTrue);
      final subOk = await subCtrl.subscribe('test@fiu.edu');
      expect(subOk, isTrue);
      expect(subCtrl.state, equals(SubscriptionState.success));
    });
  });
}
