import 'package:flutter_test/flutter_test.dart';
import 'package:miavent/core/domain/entities/event.dart';
import 'package:miavent/core/domain/entities/venue.dart';
import 'package:miavent/core/domain/usecases/deduplication_engine.dart';

void main() {
  group('DeduplicationEngine Unit Tests', () {
    test('deduplicates identical cross-platform events into a single canonical event', () {
      final now = DateTime.now();
      final venue = const Venue(
        name: 'Lincoln Road Promenade',
        address: 'Lincoln Rd, Miami Beach, FL 33139',
        latitude: 25.7907,
        longitude: -80.1300,
      );

      final eventEventbrite = Event(
        id: 'eb_101',
        title: 'Miami Beach Culture Crawl & Open Art Studios',
        description: 'Recorrido nocturno por galerías de South Beach.',
        startTime: now,
        venue: venue,
        isFree: true,
        canonicalSource: EventSource.eventbrite,
        sourceUrl: 'https://eventbrite.com/e/101',
      );

      final eventLuma = Event(
        id: 'lu_202',
        title: 'Miami Beach Culture Crawl - Open Art Studios Night',
        description: 'Recorrido de arte en South Beach con más de 15 galerías abiertas y bebidas gratis.',
        startTime: now.add(const Duration(minutes: 15)),
        venue: venue,
        isFree: true,
        canonicalSource: EventSource.luma,
        sourceUrl: 'https://lu.ma/culture-crawl',
      );

      final result = DeduplicationEngine.deduplicate([eventEventbrite, eventLuma]);

      expect(result.length, equals(1));
      expect(result.first.canonicalSource, equals(EventSource.eventbrite));
      expect(result.first.alternateSources.length, equals(1));
      expect(result.first.alternateSources.first.source, equals(EventSource.luma));
      expect(result.first.description, equals(eventLuma.description));
    });

    test('retains distinct events that take place at different times or venues', () {
      final now = DateTime.now();

      final event1 = Event(
        id: 'ev_1',
        title: 'Yoga al Atardecer en Lummus Park',
        description: 'Clase de yoga frente al mar.',
        startTime: now,
        venue: const Venue(
          name: 'Lummus Park',
          address: 'Ocean Dr',
          latitude: 25.7825,
          longitude: -80.1305,
        ),
        canonicalSource: EventSource.manual,
        sourceUrl: 'https://events.miamibeachfl.gov',
      );

      final event2 = Event(
        id: 'ev_2',
        title: 'Salsa Under the Stars en Wynwood',
        description: 'Noche de baile tropical.',
        startTime: now.add(const Duration(hours: 5)),
        venue: const Venue(
          name: 'Wynwood Marketplace',
          address: 'NW 24th St',
          latitude: 25.8000,
          longitude: -80.1980,
        ),
        canonicalSource: EventSource.manual,
        sourceUrl: 'https://wynwood.com',
      );

      final result = DeduplicationEngine.deduplicate([event1, event2]);

      expect(result.length, equals(2));
    });
  });
}
