import 'package:flutter_test/flutter_test.dart';
import 'package:miavent/core/data/repositories/events_repository_impl.dart';
import 'package:miavent/core/network/datasources/public_api_events_datasource.dart';

void main() {
  group('PublicApiEventsDatasource & Repository Direct Integration', () {
    test('PublicApiEventsDatasource returns a list (can be empty if offline)', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final ds = PublicApiEventsDatasource();
      final events = await ds.fetchRealApiEvents(page: 1, limit: 10);
      expect(events, isNotNull);
    });

    test('EventsRepositoryImpl handles pagination and fetching', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final repo = EventsRepositoryImpl();
      final events = await repo.getEvents(freeOnly: true, limit: 20);
      expect(events, isNotNull);
    });
  });
}
