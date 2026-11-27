import 'venue.dart';

enum EventSource {
  eventbrite,
  luma,
  meetup,
  manual,
}

class AlternateSourceMatch {
  final EventSource source;
  final String originalTitle;
  final String url;
  final double matchScore;

  const AlternateSourceMatch({
    required this.source,
    required this.originalTitle,
    required this.url,
    required this.matchScore,
  });

  Map<String, dynamic> toJson() {
    return {
      'source': source.name,
      'originalTitle': originalTitle,
      'url': url,
      'matchScore': matchScore,
    };
  }

  factory AlternateSourceMatch.fromJson(Map<String, dynamic> json) {
    return AlternateSourceMatch(
      source: EventSource.values.firstWhere(
        (e) => e.name == json['source'],
        orElse: () => EventSource.manual,
      ),
      originalTitle: json['originalTitle'] as String? ?? '',
      url: json['url'] as String? ?? '',
      matchScore: (json['matchScore'] as num?)?.toDouble() ?? 1.0,
    );
  }
}

class Event {
  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime? endTime;
  final Venue venue;
  final bool isFree;
  final EventSource canonicalSource;
  final String sourceUrl;
  final List<AlternateSourceMatch> alternateSources;
  final String category;
  final List<int> gradientColors;

  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    this.endTime,
    required this.venue,
    this.isFree = true,
    required this.canonicalSource,
    required this.sourceUrl,
    this.alternateSources = const [],
    this.category = 'Música & Cultura',
    this.gradientColors = const [0xFFE11D48, 0xFFF59E0B],
  });

  Event copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    Venue? venue,
    bool? isFree,
    EventSource? canonicalSource,
    String? sourceUrl,
    List<AlternateSourceMatch>? alternateSources,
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
      canonicalSource: canonicalSource ?? this.canonicalSource,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      alternateSources: alternateSources ?? this.alternateSources,
      category: category ?? this.category,
      gradientColors: gradientColors ?? this.gradientColors,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'venue': venue.toJson(),
      'isFree': isFree,
      'canonicalSource': canonicalSource.name,
      'sourceUrl': sourceUrl,
      'alternateSources': alternateSources.map((e) => e.toJson()).toList(),
      'category': category,
      'gradientColors': gradientColors,
    };
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime'] as String) : null,
      venue: Venue.fromJson(json['venue'] as Map<String, dynamic>),
      isFree: json['isFree'] as bool? ?? true,
      canonicalSource: EventSource.values.firstWhere(
        (e) => e.name == json['canonicalSource'],
        orElse: () => EventSource.manual,
      ),
      sourceUrl: json['sourceUrl'] as String? ?? '',
      alternateSources: (json['alternateSources'] as List<dynamic>?)
              ?.map((e) => AlternateSourceMatch.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      category: json['category'] as String? ?? 'Música & Cultura',
      gradientColors: (json['gradientColors'] as List<dynamic>?)?.map((e) => e as int).toList() ??
          const [0xFFE11D48, 0xFFF59E0B],
    );
  }
}
