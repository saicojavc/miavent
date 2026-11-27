class Venue {
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  const Venue({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory Venue.fromJson(Map<String, dynamic> json) {
    return Venue(
      name: json['name'] as String? ?? 'Miami Beach Venue',
      address: json['address'] as String? ?? 'Miami Beach, FL 33139',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 25.7907,
      longitude: (json['longitude'] as num?)?.toDouble() ?? -80.1300,
    );
  }
}
