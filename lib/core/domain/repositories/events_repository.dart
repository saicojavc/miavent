import '../entities/event.dart';

abstract class EventsRepository {
  Future<List<Event>> getEvents({
    double? userLat,
    double? userLng,
    double? radiusMiles,
    bool freeOnly = true,
    int page = 1,
    int limit = 50,
  });

  Future<Event?> getEventById(String id);
}
