import 'package:miavent/core/geo/geohash.dart';

class Venue {
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String geohash;

  Venue({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    String? geohash,
  }) : geohash = geohash ?? Geohash.encode(latitude, longitude, precision: 7);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Venue &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => name.hashCode ^ latitude.hashCode ^ longitude.hashCode;
}
