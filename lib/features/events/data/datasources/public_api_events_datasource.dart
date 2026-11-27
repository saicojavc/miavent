import 'dart:convert';
import 'dart:io';

import '../../domain/entities/event.dart';
import '../../domain/entities/venue.dart';

class PublicApiEventsDatasource {
  final HttpClient _client;

  PublicApiEventsDatasource({HttpClient? client})
      : _client = client ?? HttpClient();

  /// Consulta directamente las APIs públicas de FIU Localist y Miami Beach con soporte de paginación y sin datos estáticos
  Future<List<Event>> fetchRealApiEvents({int page = 1, int limit = 100}) async {
    List<Event> allFetched = [];

    // 1. FIU Localist API (hasta 180 días futuros)
    try {
      final fiuUri = Uri.parse('https://calendar.fiu.edu/api/2/events?days=180&pp=$limit&page=$page');
      final fiuReq = await _client.getUrl(fiuUri).timeout(const Duration(seconds: 5));
      final fiuResp = await fiuReq.close().timeout(const Duration(seconds: 5));

      if (fiuResp.statusCode == 200) {
        final fiuBody = await fiuResp.transform(utf8.decoder).join();
        final fiuData = json.decode(fiuBody);
        final eventsRaw = fiuData['events'] as List<dynamic>? ?? [];

        for (final item in eventsRaw) {
          final ev = item['event'] as Map<String, dynamic>? ?? {};
          final title = ev['title'] as String? ?? 'Evento FIU';
          final desc = ev['description_text'] as String? ?? '';
          final isFree = ev['free'] == true;

          final geo = ev['geo'] as Map<String, dynamic>? ?? {};
          final lat = (geo['latitude'] as num?)?.toDouble() ?? 25.7562;
          final lng = (geo['longitude'] as num?)?.toDouble() ?? -80.3754;

          final locationName = ev['location_name'] as String? ?? 'FIU MMC Campus';
          final url = ev['localist_url'] as String? ?? 'https://calendar.fiu.edu';

          final instances = ev['event_instances'] as List<dynamic>? ?? [];
          if (instances.isNotEmpty) {
            for (final instObj in instances) {
              final inst = instObj['event_instance'] as Map<String, dynamic>? ?? {};
              final startStr = inst['start'] as String?;
              if (startStr != null) {
                allFetched.add(Event(
                  id: 'fiu_${ev['id']}_${inst['id']}',
                  title: title,
                  description: desc,
                  startTime: DateTime.parse(startStr),
                  venue: Venue(
                    name: locationName,
                    address: geo['street'] as String? ?? '11200 SW 8th St, Miami, FL 33199',
                    latitude: lat,
                    longitude: lng,
                  ),
                  isFree: isFree,
                  canonicalSource: EventSource.manual,
                  sourceUrl: url,
                  category: 'Académico & Comunidad',
                ));
              }
            }
          }
        }
      }
    } catch (_) {
      // Si FIU no responde, continuar con Miami Beach
    }

    // 2. Miami Beach WordPress Tribe Events API
    try {
      final mbUri = Uri.parse('https://events.miamibeachfl.gov/wp-json/tribe/events/v1/events?per_page=$limit&page=$page');
      final mbReq = await _client.getUrl(mbUri).timeout(const Duration(seconds: 5));
      final mbResp = await mbReq.close().timeout(const Duration(seconds: 5));

      if (mbResp.statusCode == 200) {
        final mbBody = await mbResp.transform(utf8.decoder).join();
        final mbData = json.decode(mbBody);
        final eventsRaw = mbData['events'] as List<dynamic>? ?? [];

        for (final ev in eventsRaw) {
          if (ev is Map<String, dynamic>) {
            final title = ev['title'] as String? ?? 'Evento Miami Beach';
            final desc = ev['description'] as String? ?? '';
            final cost = (ev['cost'] as String? ?? '').trim().toLowerCase();
            final isFree = cost.isEmpty || cost == 'free' || cost == '0' || cost == 'gratis';

            final venue = ev['venue'] as Map<String, dynamic>? ?? {};
            final lat = (venue['geo_lat'] as num?)?.toDouble() ?? 25.7907;
            final lng = (venue['geo_lng'] as num?)?.toDouble() ?? -80.1300;
            final venueName = venue['venue'] as String? ?? 'Miami Beach Venue';
            final address = venue['address'] as String? ?? 'Miami Beach, FL 33139';
            final url = ev['url'] as String? ?? 'https://events.miamibeachfl.gov/events/';

            final startDate = ev['date_utc'] as String? ?? ev['start_date'] as String?;
            if (startDate != null) {
              allFetched.add(Event(
                id: 'miami_beach_${ev['id']}',
                title: title,
                description: desc,
                startTime: DateTime.parse(startDate),
                venue: Venue(
                  name: venueName,
                  address: address,
                  latitude: lat,
                  longitude: lng,
                ),
                isFree: isFree,
                canonicalSource: EventSource.manual,
                sourceUrl: url,
                category: 'Música & Cultura',
              ));
            }
          }
        }
      }
    } catch (_) {
      // Si Miami Beach no responde, continuar
    }

    return allFetched;
  }
}
