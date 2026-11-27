import '../../domain/entities/event.dart';
import '../../domain/repositories/events_repository.dart';
import '../../domain/usecases/deduplication_engine.dart';
import '../../domain/usecases/geohash.dart';
import '../../network/datasources/public_api_events_datasource.dart';

class EventsRepositoryImpl implements EventsRepository {
  final PublicApiEventsDatasource _apiDatasource;
  List<Event>? _cachedDeduplicatedEvents;

  EventsRepositoryImpl({PublicApiEventsDatasource? apiDatasource})
      : _apiDatasource = apiDatasource ?? PublicApiEventsDatasource();

  @override
  Future<List<Event>> getEvents({
    double? userLat,
    double? userLng,
    double? radiusMiles,
    bool freeOnly = true,
    int page = 1,
    int limit = 50,
  }) async {
    // Simula latencia corta
    await Future.delayed(const Duration(milliseconds: 100));

    if (_cachedDeduplicatedEvents == null) {
      final rawEvents = await _apiDatasource.fetchRealApiEvents(page: page, limit: limit);
      // ignore: avoid_print
      print('DEBUG: rawEvents fetched = ${rawEvents.length}');
      _cachedDeduplicatedEvents = DeduplicationEngine.deduplicate(rawEvents);
      // ignore: avoid_print
      print('DEBUG: deduped = ${_cachedDeduplicatedEvents?.length}');
    }

    var list = List<Event>.from(_cachedDeduplicatedEvents!);

    // Filtro por precio (solo gratuitos)
    if (freeOnly) {
      list = list.where((e) => e.isFree).toList();
    }
    // ignore: avoid_print
    print('DEBUG: after freeOnly filter = ${list.length}');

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
