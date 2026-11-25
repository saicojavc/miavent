import 'dart:math' as math;

/// Utilidad Geohash determinista de precisión 7 (~153m x 153m) y cálculo de proximidad
class Geohash {
  static const String base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  /// Codifica latitud y longitud en una cadena geohash
  static String encode(double latitude, double longitude, {int precision = 7}) {
    double minLat = -90.0, maxLat = 90.0;
    double minLng = -180.0, maxLng = 180.0;
    StringBuffer hash = StringBuffer();

    bool isEven = true;
    int bit = 0;
    int ch = 0;

    while (hash.length < precision) {
      if (isEven) {
        double mid = (minLng + maxLng) / 2;
        if (longitude >= mid) {
          ch |= (1 << (4 - bit));
          minLng = mid;
        } else {
          maxLng = mid;
        }
      } else {
        double mid = (minLat + maxLat) / 2;
        if (latitude >= mid) {
          ch |= (1 << (4 - bit));
          minLat = mid;
        } else {
          maxLat = mid;
        }
      }

      isEven = !isEven;
      if (bit < 4) {
        bit++;
      } else {
        hash.write(base32[ch]);
        bit = 0;
        ch = 0;
      }
    }

    return hash.toString();
  }

  /// Calcula la distancia en millas entre dos coordenadas (fórmula de Haversine)
  static double distanceInMiles(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadiusMiles = 3958.8;
    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);

    double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusMiles * c;
  }

  /// Distancia euclidiana aproximada en metros para validación de candidatos cercanos
  static double distanceInMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    return distanceInMiles(lat1, lon1, lat2, lon2) * 1609.34;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180.0);
  }
}
