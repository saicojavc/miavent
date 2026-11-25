import 'venue.dart';

enum EventSource {
  eventbrite,
  luma,
  meetup,
  manual,
}

enum ReviewStatus {
  approved,
  pendingReview,
  flagged,
}

EventSource parseEventSource(String? str) {
  if (str == null) return EventSource.manual;
  final s = str.toLowerCase();
  if (s.contains('eventbrite')) return EventSource.eventbrite;
  if (s.contains('luma')) return EventSource.luma;
  if (s.contains('meetup')) return EventSource.meetup;
  return EventSource.manual;
}

class AlternateSource {
  final EventSource source;
  final String url;
  final String originalTitle;
  final double matchScore;

  const AlternateSource({
    required this.source,
    required this.url,
    required this.originalTitle,
    required this.matchScore,
  });
}

class Event {
  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime? endTime;
  final Venue venue;
  final bool isFree;
  final double? priceUsd;
  final EventSource canonicalSource;
  final String sourceUrl;
  final List<AlternateSource> alternateSources;
  final ReviewStatus reviewStatus;
  final String category;
  final List<int> gradientColors; // 2 colores ARGB para el hero banner

  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    this.endTime,
    required this.venue,
    this.isFree = true,
    this.priceUsd,
    required this.canonicalSource,
    required this.sourceUrl,
    this.alternateSources = const [],
    this.reviewStatus = ReviewStatus.approved,
    this.category = 'Comunidad',
    this.gradientColors = const [0xFF1E293B, 0xFF0F172A],
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    final venueJson = json['venue'] as Map<String, dynamic>? ?? {};
    final venue = Venue(
      name: venueJson['name'] as String? ?? 'Miami Venue',
      address: venueJson['address'] as String? ?? '',
      latitude: (venueJson['lat'] as num?)?.toDouble() ?? 25.7617,
      longitude: (venueJson['lng'] as num?)?.toDouble() ?? -80.1918,
      geohash: venueJson['geohash7'] as String?,
    );

    final alternatesRaw = json['alternate_sources'];
    List<AlternateSource> alternates = [];
    if (alternatesRaw is List) {
      alternates = alternatesRaw.map((a) {
        if (a is Map<String, dynamic>) {
          return AlternateSource(
            source: parseEventSource(a['source'] as String?),
            url: a['url'] as String? ?? '',
            originalTitle: a['title'] as String? ?? (a['originalTitle'] as String? ?? ''),
            matchScore: (a['match_score'] as num?)?.toDouble() ?? (a['matchScore'] as num?)?.toDouble() ?? 0.8,
          );
        }
        return null;
      }).whereType<AlternateSource>().toList();
    }

    final startTimeStr = json['start_utc'] as String? ?? json['startTime'] as String? ?? DateTime.now().toIso8601String();
    final endTimeStr = json['end_utc'] as String? ?? json['endTime'] as String?;

    return Event(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      startTime: DateTime.parse(startTimeStr),
      endTime: endTimeStr != null ? DateTime.parse(endTimeStr) : null,
      venue: venue,
      isFree: json['is_free'] == true || json['is_free'] == 1 || json['isFree'] == true,
      priceUsd: (json['price_min'] as num?)?.toDouble() ?? (json['priceUsd'] as num?)?.toDouble(),
      canonicalSource: parseEventSource(json['source'] as String? ?? json['canonicalSource'] as String?),
      sourceUrl: json['url'] as String? ?? json['sourceUrl'] as String? ?? '',
      alternateSources: alternates,
      reviewStatus: ReviewStatus.approved,
      category: json['category'] as String? ?? 'Comunidad',
    );
  }

  Event copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    Venue? venue,
    bool? isFree,
    double? priceUsd,
    EventSource? canonicalSource,
    String? sourceUrl,
    List<AlternateSource>? alternateSources,
    ReviewStatus? reviewStatus,
    String? category,
    List<int>? gradientColors,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      venue: venue ?? this.venue,
      isFree: isFree ?? this.isFree,
      priceUsd: priceUsd ?? this.priceUsd,
      canonicalSource: canonicalSource ?? this.canonicalSource,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      alternateSources: alternateSources ?? this.alternateSources,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      category: category ?? this.category,
      gradientColors: gradientColors ?? this.gradientColors,
    );
  }
}
