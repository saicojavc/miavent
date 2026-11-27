class UserSubscription {
  final String email;
  final List<String> preferredZones;
  final DateTime subscribedAt;

  const UserSubscription({
    required this.email,
    required this.preferredZones,
    required this.subscribedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'preferredZones': preferredZones,
      'subscribedAt': subscribedAt.toIso8601String(),
    };
  }

  factory UserSubscription.fromJson(Map<String, dynamic> json) {
    return UserSubscription(
      email: json['email'] as String,
      preferredZones: (json['preferredZones'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      subscribedAt: DateTime.parse(json['subscribedAt'] as String),
    );
  }
}
