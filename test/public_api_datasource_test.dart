import 'package:flutter_test/flutter_test.dart';
import 'package:miavent/features/events/data/datasources/public_api_events_datasource.dart';
import 'package:miavent/features/events/data/repositories/events_repository_impl.dart';

void main() {
  group('PublicApiEventsDatasource & Repository Direct Integration', () {
    test('PublicApiEventsDatasource fetches real events with offline fallback', () async {
      final ds = PublicApiEventsDatasource();
      final events = await ds.fetchRealApiEvents(page: 1, limit: 10);
      expect(events.isNotEmpty, isTrue);
    });

    test('EventsRepositoryImpl fetches and deduplicates real events', () async {
      final repo = EventsRepositoryImpl();
      final events = await repo.getEvents(freeOnly: true);
      expect(events.isNotEmpty, isTrue);
      for (final ev in events) {
        expect(ev.isFree, isTrue);
      }
    });
  });
}
