import 'package:miavent/core/geo/geohash.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/events_repository.dart';
import '../../domain/services/deduplication_engine.dart';
import '../datasources/mock_events_datasource.dart';

class EventsRepositoryImpl implements EventsRepository {
  List<Event>? _cachedDeduplicatedEvents;

  @override
  Future<List<Event>> getEvents({
    double? userLat,
    double? userLng,
    double? radiusMiles,
    bool freeOnly = true,
  }) async {
    // Simula una breve latencia de red/disco de 150ms
    await Future.delayed(const Duration(milliseconds: 150));

    if (_cachedDeduplicatedEvents == null) {
      final raw = MockEventsDatasource.getRawScrapedEvents();
      _cachedDeduplicatedEvents = DeduplicationEngine.deduplicate(raw);
    }

    var list = List<Event>.from(_cachedDeduplicatedEvents!);

    // Filtro por precio (solo gratuitos)
    if (freeOnly) {
      list = list.where((e) => e.isFree).toList();
    }

    // Filtro por radio de distancia si el usuario proporciona coordenadas
    if (userLat != null && userLng != null && radiusMiles != null) {
      list = list.where((e) {
        double dist = Geohash.distanceInMiles(
          userLat,
          userLng,
          e.venue.latitude,
          e.venue.longitude,
        );
        return dist <= radiusMiles;
      }).toList();
    }

    // Orden cronológico
    list.sort((a, b) => a.startTime.compareTo(b.startTime));

    return list;
  }

  @override
  Future<Event?> getEventById(String id) async {
    final events = await getEvents(freeOnly: false);
    for (final e in events) {
      if (e.id == id) return e;
    }
    return null;
  }
}
