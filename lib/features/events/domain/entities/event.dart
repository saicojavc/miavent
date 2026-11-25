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
