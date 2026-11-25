import 'dart:convert';
import 'dart:io';

import '../../domain/entities/event.dart';

class RemoteEventsDatasource {
  final String baseUrl;
  final HttpClient _client;

  RemoteEventsDatasource({
    this.baseUrl = 'http://localhost:8080',
    HttpClient? client,
  }) : _client = client ?? HttpClient();

  /// Deserializa un String JSON de la API canónica (/events) a una lista de entidades Event
  List<Event> parseEventsPayload(String jsonBody) {
    final Map<String, dynamic> data = json.decode(jsonBody);
    final List<dynamic> eventsList = data['events'] as List<dynamic>? ?? [];

    return eventsList
        .map((e) => Event.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Realiza una solicitud HTTP a /events con los filtros de la ubicación
  Future<List<Event>> fetchEvents({
    double? userLat,
    double? userLng,
    double? radiusMiles,
    bool freeOnly = true,
  }) async {
    final queryParams = <String, String>{
      'free': freeOnly ? 'true' : 'false',
    };
    if (userLat != null) queryParams['lat'] = userLat.toString();
    if (userLng != null) queryParams['lng'] = userLng.toString();
    if (radiusMiles != null) queryParams['radius'] = radiusMiles.toString();

    final uri = Uri.parse('$baseUrl/events').replace(queryParameters: queryParams);

    final request = await _client.getUrl(uri).timeout(const Duration(seconds: 3));
    final response = await request.close().timeout(const Duration(seconds: 3));

    if (response.statusCode == 200) {
      final body = await response.transform(utf8.decoder).join();
      return parseEventsPayload(body);
    } else {
      throw HttpException('HTTP Error ${response.statusCode} from events server');
    }
  }
}
