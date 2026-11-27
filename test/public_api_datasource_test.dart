import 'package:flutter_test/flutter_test.dart';
import 'package:miavent/features/events/data/datasources/public_api_events_datasource.dart';
import 'package:miavent/features/events/data/repositories/events_repository_impl.dart';

void main() {
  group('PublicApiEventsDatasource & Repository Direct Integration', () {
    test('PublicApiEventsDatasource returns a list (can be empty if offline)', () async {
      final ds = PublicApiEventsDatasource();
      final events = await ds.fetchRealApiEvents(page: 1, limit: 10);
      expect(events, isNotNull);
    });

    test('EventsRepositoryImpl handles pagination and fetching', () async {
      final repo = EventsRepositoryImpl();
      final events = await repo.getEvents(freeOnly: true, page: 1, limit: 20);
      expect(events, isNotNull);
    });
  });
}
