import '../entities/event.dart';

abstract class EventsRepository {
  /// Obtiene los eventos deduplicados y filtrados
  Future<List<Event>> getEvents({
    double? userLat,
    double? userLng,
    double? radiusMiles,
    bool freeOnly = true,
  });

  /// Detalle de un evento específico
  Future<Event?> getEventById(String id);
}
