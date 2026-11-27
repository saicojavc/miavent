import 'dart:math';

class Geohash {
  static const String _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  /// Codifica coordenadas de latitud/longitud en un Geohash en Base32
  static String encode(double latitude, double longitude, {int precision = 7}) {
    bool isEven = true;
    int bit = 0;
    int ch = 0;
    String geohash = '';

    double latMin = -90.0, latMax = 90.0;
    double lonMin = -180.0, lonMax = 180.0;

    while (geohash.length < precision) {
      if (isEven) {
        double lonMid = (lonMin + lonMax) / 2;
        if (longitude >= lonMid) {
          ch |= (1 << (4 - bit));
          lonMin = lonMid;
        } else {
          lonMax = lonMid;
        }
      } else {
        double latMid = (latMin + latMax) / 2;
        if (latitude >= latMid) {
          ch |= (1 << (4 - bit));
          latMin = latMid;
        } else {
          latMax = latMid;
        }
      }

      isEven = !isEven;
      if (bit < 4) {
        bit++;
      } else {
        geohash += _base32[ch];
        bit = 0;
        ch = 0;
      }
    }

    return geohash;
  }

  /// Calcula la distancia Haversine en millas entre dos coordenadas
  static double distanceInMiles(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadiusMiles = 3958.8; // Radio medio de la Tierra en millas

    final double dLat = _toRadians(lat2 - lat1);
    final double dLon = _toRadians(lon2 - lon1);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadiusMiles * c;
  }

  static double _toRadians(double degree) {
    return degree * pi / 180.0;
  }
}
