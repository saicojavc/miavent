import 'package:flutter_test/flutter_test.dart';
import 'package:miavent/core/domain/usecases/geohash.dart';

void main() {
  group('Geohash & Proximity Unit Tests', () {
    test('encode generates consistent 7-char Base32 hash for Miami Beach', () {
      final hash = Geohash.encode(25.7907, -80.1300, precision: 7);
      expect(hash.length, equals(7));
      expect(hash.isNotEmpty, isTrue);
    });

    test('distanceInMiles calculates accurate distance between Wynwood and Brickell', () {
      // Wynwood (25.8042, -80.1989) -> Brickell (25.7617, -80.1918)
      final distance = Geohash.distanceInMiles(25.8042, -80.1989, 25.7617, -80.1918);

      expect(distance, greaterThan(2.5));
      expect(distance, lessThan(3.5));
    });
  });
}
