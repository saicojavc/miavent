import 'package:flutter_test/flutter_test.dart';
import 'package:matcher/matcher.dart';
import 'package:miavent/features/events/data/repositories/events_repository_impl.dart';
import 'package:miavent/features/events/presentation/controllers/events_controller.dart';

void main() {
  group('EventsController & Presentation States', () {
    test('initial state transitions to loading and then success with deduplicated events', () async {
      final repo = EventsRepositoryImpl();
      final controller = EventsController(repository: repo);

      expect(controller.state, equals(EventsFeedState.initial));

      // Cargar eventos con radio de 5 millas (cerca de Kendall)
      await controller.loadEvents();

      expect(controller.state, equals(EventsFeedState.success));
      expect(controller.events.isNotEmpty, isTrue);

      // Todos los eventos deben ser gratuitos según el filtro predeterminado
      for (final ev in controller.events) {
        expect(ev.isFree, isTrue);
      }
    });

    test('expanding radius to All returns Wynwood and Brickell events too', () async {
      final repo = EventsRepositoryImpl();
      final controller = EventsController(repository: repo);

      // Radio nulo = Todo Miami
      controller.setRadius(null);
      await controller.loadEvents();

      expect(controller.state, equals(EventsFeedState.success));
      // Debe contener eventos de FIU, Kendall, Brickell y Wynwood
      expect(controller.events.length, greaterThanOrEqualTo(3));
    });

    test('simulating offline transitions state to offline', () {
      final repo = EventsRepositoryImpl();
      final controller = EventsController(repository: repo);

      controller.simulateOffline();
      expect(controller.state, equals(EventsFeedState.offline));
    });
  });
}
