import 'package:miavent/features/events/data/datasources/remote_events_datasource.dart';
import 'package:miavent/features/events/data/repositories/events_repository_impl.dart';
import 'package:miavent/features/events/domain/entities/event.dart';

void _assert(bool condition, String message) {
  if (!condition) {
    throw Exception('FAILED: $message');
  }
}

Future<void> main() async {
  print('[RemoteEventsDatasource Test] Iniciando pruebas de deserialización y fallback...');

  final datasource = RemoteEventsDatasource();

  // 1. JSON Canónico de Prueba
  const sampleJson = '''
  {
    "count": 2,
    "events": [
      {
        "id": "mock_eventbrite:eb-01",
        "source": "mock_eventbrite",
        "source_id": "eb-01",
        "title": "Kendall Community Farmers Market",
        "description": "Mercado local en Kendall",
        "start_utc": "2026-11-25T14:00:00+00:00",
        "end_utc": "2026-11-25T18:00:00+00:00",
        "timezone": "America/New_York",
        "is_free": true,
        "price_min": 0.0,
        "venue": {
          "name": "Indian Hammocks Park",
          "address": "11395 SW 79th St",
          "lat": 25.6945,
          "lng": -80.3789,
          "geohash7": "dhw0r5x"
        },
        "category": "Mercados & Gastro",
        "url": "https://eventbrite.com/e/1",
        "alternate_sources": [
          {
            "source": "luma",
            "url": "https://lu.ma/1",
            "title": "Kendall Farmers Market",
            "match_score": 0.88
          }
        ]
      }
    ]
  }
  ''';

  final events = datasource.parseEventsPayload(sampleJson);
  _assert(events.length == 1, 'Debe deserializar exactamente 1 evento');

  final ev = events.first;
  _assert(ev.id == 'mock_eventbrite:eb-01', 'ID del evento debe coincidir');
  _assert(ev.title == 'Kendall Community Farmers Market', 'Título debe coincidir');
  _assert(ev.isFree == true, 'Debe ser gratuito');
  _assert(ev.venue.name == 'Indian Hammocks Park', 'Nombre de venue debe coincidir');
  _assert(ev.venue.latitude == 25.6945, 'Latitud del venue debe coincidir');
  _assert(ev.alternateSources.length == 1, 'Debe deserializar 1 fuente alternativa');
  _assert(ev.alternateSources.first.source == EventSource.luma, 'Fuente alternativa debe ser Luma');
  _assert(ev.alternateSources.first.matchScore == 0.88, 'Match score debe ser 0.88');
  print('  [PASS] Deserialización de payload JSON canónico');

  // 2. Prueba de Fallback en Repositorio ante fallo de red
  final offlineRepo = EventsRepositoryImpl(
    remoteDatasource: RemoteEventsDatasource(baseUrl: 'http://invalid-host:9999'),
  );

  final fallbackEvents = await offlineRepo.getEvents(freeOnly: true);
  _assert(fallbackEvents.isNotEmpty, 'El repositorio debe hacer fallback a eventos mock si el backend no responde');
  print('  [PASS] Fallback a datos mock ante error de conexión remota');

  print('[RemoteEventsDatasource Test] Pruebas pasaron con éxito (0 fallos).');
}
