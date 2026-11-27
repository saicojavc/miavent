import 'package:flutter_test/flutter_test.dart';
import 'package:miavent/core/data/repositories/events_repository_impl.dart';
import 'package:miavent/core/domain/entities/event.dart';
import 'package:miavent/core/domain/entities/venue.dart';
import 'package:miavent/core/domain/usecases/deduplication_engine.dart';
import 'package:miavent/core/domain/usecases/geohash.dart';
import 'package:miavent/core/domain/usecases/text_normalizer.dart';
import 'package:miavent/features/subscription/presentation/controllers/subscription_controller.dart';

void main() {
  group('Miavent Deterministic Verification Suite', () {
    test('[1/5] TextNormalizer limpia acentos, caracteres raros y stopwords', () {
      final input = '¡Evento gratis en el centro de Miami!';
      final cleaned = TextNormalizer.clean(input);
      expect(cleaned, equals('evento centro'));
    });

    test('[2/5] Geohash & Proximidad calcula distancias con precisión', () {
      // Coordenadas conocidas: Kendall vs Downtown Miami
      final kendallLat = 25.6792;
      final kendallLng = -80.3178;
      final downtownLat = 25.7743;
      final downtownLng = -80.1937;

      final dist = Geohash.distanceInMiles(kendallLat, kendallLng, downtownLat, downtownLng);
      expect(dist, greaterThan(10.0));
      expect(dist, lessThan(15.0));
    });

    test('[3/5] DeduplicationEngine unifica eventos duplicados de fuentes cruzadas', () {
      final now = DateTime.now();
      final events = [
        Event(
          id: 'ev_0',
          title: 'Salsa & Bachata Night en Wynwood',
          description: 'Noche tropical.',
          startTime: now,
          venue: const Venue(name: 'Wynwood', address: 'NW 24th St', latitude: 25.8000, longitude: -80.1980),
          canonicalSource: EventSource.manual,
          sourceUrl: 'https://wynwood.com',
        ),
        Event(
          id: 'ev_1',
          title: 'Salsa & Bachata Night en Wynwood',
          description: 'Noche tropical de baile.',
          startTime: now.add(const Duration(minutes: 10)),
          venue: const Venue(name: 'Wynwood', address: 'NW 24th St', latitude: 25.8000, longitude: -80.1980),
          canonicalSource: EventSource.eventbrite,
          sourceUrl: 'https://eventbrite.com',
        ),
      ];

      final deduped = DeduplicationEngine.deduplicate(events);
      expect(deduped.length, equals(1));
    });

    test('[4/5] EventsRepository con datos de Miami', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final repo = EventsRepositoryImpl();
      final events = await repo.getEvents();

      expect(events.isNotEmpty, isTrue);
      expect(events.first.title.isNotEmpty, isTrue);
    });

    test('[5/5] SubscriptionController valida correo y almacena preferencias', () async {
      final controller = SubscriptionController();
      final ok = await controller.subscribe('vecino@brickell.com');

      expect(ok, isTrue);
      expect(controller.currentSubscription?.email, equals('vecino@brickell.com'));
    });
  });
}
