// ignore_for_file: avoid_print

import 'package:miavent/core/geo/geohash.dart';
import 'package:miavent/core/utils/fuzzy_matcher.dart';
import 'package:miavent/core/utils/text_normalizer.dart';
import 'package:miavent/features/events/data/datasources/remote_events_datasource.dart';
import 'package:miavent/features/events/data/repositories/events_repository_impl.dart';
import 'package:miavent/features/events/domain/entities/event.dart';
import 'package:miavent/features/events/domain/entities/venue.dart';
import 'package:miavent/features/events/domain/services/deduplication_engine.dart';

void _assert(bool condition, String message) {
  if (!condition) {
    throw Exception('FAILED: $message');
  }
}

Future<void> main() async {
  print('========================================================');
  print('  MIAVENT: SUITE DE VERIFICACIÓN DETERMINISTA (FACTORY)  ');
  print('========================================================\n');

  // 1. TextNormalizer & FuzzyMatcher
  print('[1/5] Comprobando TextNormalizer y FuzzyMatcher...');
  String norm = TextNormalizer.normalize('¡Fiesta de la Música & Arte en Miami!');
  _assert(norm == 'fiesta de la musica arte en miami', 'TextNormalizer failed: $norm');

  String venueNorm = TextNormalizer.normalizeVenue('The LAB Miami Coworking, LLC - Suite 400');
  _assert(venueNorm == 'lab miami coworking 400', 'normalizeVenue failed: $venueNorm');

  double simHigh = FuzzyMatcher.combinedTitleSimilarity(
    'Kendall Community Farmers & Makers Market',
    'Kendall Community Farmers and Makers Market - Free Admission',
  );
  _assert(simHigh > 0.80, 'High similarity failed: $simHigh');

  double simLow = FuzzyMatcher.combinedTitleSimilarity(
    'Python Miami Devs Meetup',
    'Brickell Jazz Under the Stars',
  );
  _assert(simLow < 0.40, 'Low similarity failed: $simLow');
  print('  [PASS] Normalización y similitud difusa (Levenshtein + Jaccard)');

  // 2. Geohash & Proximidad Haversine
  print('\n[2/5] Comprobando Geohash (precisión 7) y Proximidad...');
  String hash = Geohash.encode(25.6792, -80.3178, precision: 7);
  _assert(hash.length == 7, 'Geohash length must be 7');
  _assert(hash.startsWith('dhw'), 'Geohash prefix for Miami Kendall must be dhw: $hash');

  double dist = Geohash.distanceInMiles(25.6792, -80.3178, 25.7668, -80.1931);
  _assert(dist > 8.0 && dist < 12.0, 'Kendall to Brickell distance ($dist mi) out of expected range');
  print('  [PASS] Codificación Geohash y cálculo de distancia ($dist millas)');

  // 3. DeduplicationEngine (Fusión canónica y preservación de fuentes alternativas)
  print('\n[3/5] Comprobando Motor de Deduplicación...');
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
  _assert(dedupResult.length == 1, 'Deduplication must collapse 2 candidates into 1');
  _assert(dedupResult.first.canonicalSource == EventSource.eventbrite, 'Eventbrite must be canonical');
  _assert(dedupResult.first.alternateSources.length == 1, 'Alternate source must be preserved');
  _assert(dedupResult.first.alternateSources.first.source == EventSource.luma, 'Luma must be alternate source');
  _assert(dedupResult.first.alternateSources.first.url == 'https://lu.ma/1', 'URL must match');
  print('  [PASS] Fusión canónica (Eventbrite > Luma) y registro en alternateSources');

  // 4. EventsRepository (Filtrado por radio, gratis y orden cronológico)
  print('\n[4/5] Comprobando EventsRepository con datos de Miami...');
  final repo = EventsRepositoryImpl();

  // Radio 5 millas desde Kendall (lat 25.6792, lon -80.3178)
  final kendallEvents = await repo.getEvents(
    userLat: 25.6792,
    userLng: -80.3178,
    radiusMiles: 5.0,
    freeOnly: true,
  );
  _assert(kendallEvents.isNotEmpty, 'Debe haber eventos en Kendall dentro de 5 millas');
  for (final e in kendallEvents) {
    _assert(e.isFree, 'Todos los eventos deben ser gratuitos');
  }

  // Radio amplio (Todo Miami)
  final allEvents = await repo.getEvents(
    userLat: 25.6792,
    userLng: -80.3178,
    radiusMiles: null,
    freeOnly: true,
  );
  _assert(allEvents.length > kendallEvents.length, 'Todo Miami debe incluir más eventos que solo Kendall');
  print('  [PASS] Filtrado por geolocalización y exclusión de eventos pagos');

  // 5. RemoteEventsDatasource & Fallback
  print('\n[5/5] Comprobando RemoteEventsDatasource y Fallback...');
  final remoteDs = RemoteEventsDatasource();
  const jsonSample = '''
  {
    "events": [
      {
        "id": "fiu_localist:52516386891686",
        "title": "Spring Registration",
        "description": "Registration at FIU",
        "start_utc": "2026-11-25T05:00:00+00:00",
        "timezone": "America/New_York",
        "is_free": true,
        "venue": {"name": "FIU MMC", "lat": 25.7562, "lng": -80.3754},
        "source": "fiu_localist",
        "url": "https://calendar.fiu.edu"
      }
    ]
  }
  ''';
  final parsedRemote = remoteDs.parseEventsPayload(jsonSample);
  _assert(parsedRemote.length == 1, 'Debe parsear el payload remoto de 1 evento');
  _assert(parsedRemote.first.title == 'Spring Registration', 'Título debe coincidir');

  final offlineRepo = EventsRepositoryImpl(
    remoteDatasource: RemoteEventsDatasource(baseUrl: 'http://localhost:99999'),
  );
  final offlineEvents = await offlineRepo.getEvents(freeOnly: true);
  _assert(offlineEvents.isNotEmpty, 'El repositorio debe ofrecer fallback transparente a mock local');
  print('  [PASS] Deserialización canónica y fallback ante error de red');

  print('\n========================================================');
  print('  TODOS LOS CHECKS DETERMINISTAS PASARON (0 FALLOS)     ');
  print('========================================================');
}
