class Subscription {
  final String email;
  final List<String> preferredZones;
  final DateTime subscribedAt;

  const Subscription({
    required this.email,
    required this.preferredZones,
    required this.subscribedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'preferred_zones': preferredZones,
      'subscribed_at': subscribedAt.toIso8601String(),
    };
  }

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      email: json['email'] as String? ?? '',
      preferredZones: (json['preferred_zones'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      subscribedAt: json['subscribed_at'] != null
          ? DateTime.parse(json['subscribed_at'] as String)
          : DateTime.now(),
    );
  }
}
