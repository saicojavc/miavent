import 'package:flutter_test/flutter_test.dart';
import 'package:matcher/matcher.dart';
import 'package:miavent/core/geo/geohash.dart';

void main() {
  group('Geohash & Distance calculation', () {
    test('encodes Kendall coordinates correctly to precision 7', () {
      // Kendall coordinates: lat 25.6792, lon -80.3178
      String hash = Geohash.encode(25.6792, -80.3178, precision: 7);
      expect(hash.length, equals(7));
      expect(hash.startsWith('dhw'), isTrue); // Prefijo estándar del área metropolitana de Miami
    });

    test('calculates accurate distance between Kendall and Brickell', () {
      // Kendall: 25.6792, -80.3178
      // Brickell: 25.7668, -80.1931
      double distanceMiles = Geohash.distanceInMiles(
        25.6792,
        -80.3178,
        25.7668,
        -80.1931,
      );

      // La distancia real entre Kendall y Brickell es de aproximadamente 9 a 11 millas en línea recta
      expect(distanceMiles, greaterThan(8.0));
      expect(distanceMiles, lessThan(12.0));
    });

    test('distance between identical points is zero', () {
      double dist = Geohash.distanceInMiles(25.6792, -80.3178, 25.6792, -80.3178);
      expect(dist, closeTo(0.0, 0.001));
    });
  });
}
